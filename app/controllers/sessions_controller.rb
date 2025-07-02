class SessionsController < Clearance::BaseController
  before_action :redirect_signed_in_users, only: [:new]
  skip_before_action :require_login, only: [:create, :dev_login, :new, :destroy], raise: false
  before_action :get_core_users, only: [:create, :dev_login, :new]

  layout "minimal"

  def index
    # Doesn't do anything. Need it anyways
  end

  def create
    @user = authenticate(params)
    skip_authorization

    sign_in(@user) do |status|
      if status.success?
        redirect_to(niiwin.ns_personal_root_path, status: :see_other)
      else
        flash.now.alert = status.failure_message
        render template: "sessions/new", status: :unauthorized
      end
    end
  end

  def dev_login
    skip_authorization
    if Rails.env.development? && params[:password] == "niiwin"
      @user = NsUser.find_by(email: params[:email])

      sign_in(@user) do |status|
        if status.success?
          redirect_to(niiwin.ns_personal_root_path, status: :see_other)
        else
          flash.now.alert = status.failure_message
          render template: "sessions/new", status: :unauthorized
        end
      end
    else
      flash.now.alert = "This action is allowed only in the development environment"
      render template: "sessions/new", status: :unauthorized
    end
  end

  def destroy
    skip_authorization
    sign_out
    redirect_to(url_after_destroy, status: :see_other)
  end

  def new
    skip_authorization
    render template: "sessions/new"
  end

  private

  def redirect_signed_in_users
    if signed_in?
      redirect_to(url_for_signed_in_users, status: :see_other)
    end
  end

  def url_after_create
    Clearance.configuration.redirect_url
  end

  def url_after_destroy
    sign_in_url
  end

  def url_for_signed_in_users
    url_after_create
  end

  # Renders a list of core user emails to use for "backdoor" auto-login access
  def get_core_users
    return unless policy([:niiwin, :ni_info, :base]).show_login_shortcuts?

    emails = %w[
      app-data-admin@niiwin.dev
      app-data-viewer@niiwin.dev
      app-developer@niiwin.dev
      app-policy-admin@niiwin.dev
      app-policy-viewer@niiwin.dev
      app-user@niiwin.dev
      software-developer@niiwin.dev
    ]

    # .map get the users and preserves the order that they appear in the array above (devs first)
    @core_users = emails.map { |email| NsUser.find_by(email: email) }.compact
  end
end
