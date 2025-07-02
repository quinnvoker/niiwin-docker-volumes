class ApplicationController
  module ManagedByNiiwin
    extend ActiveSupport::Concern

    included do
      protect_from_forgery with: :exception

      include Clearance::Controller
      include Niiwin::LoadPermittedNiWorkspacesMixin
      include ::Pundit
      after_action :verify_authorized, except: :index
      after_action :verify_policy_scoped, only: :index
      before_action :require_login

      helper Niiwin::DisplayHelper
      helper Niiwin::NsUiComponentsV1Helper
      helper Shared::NiButtonsHelper

      rescue_from Pundit::NotAuthorizedError, with: :user_not_authorized
    end

    def no_permissions
      skip_authorization
      render "shared/no_permissions", status: :unauthorized
    end

    protected

    # Method provided by Rails.
    # Appends the Niiwin shared view templates path to the list of paths that Rails will use when searching for a
    # template. This allows a Niiwin app to use templates in the usual Rails locations and, only if no matching template
    # exists there, use the default Niiwin template as a fallback.
    def _prefixes
      super << "niiwin/ns_data/ni_ar_instances"
    end

    # Method provided by Rails.
    # Allow specifying a view template via the `#ni_<action>_template` methods (for index, show, new and edit)
    def default_render
      super and return unless %w[index show new edit].include?(action_name.to_s)

      template_method = "ni_#{action_name}_template"
      if (template_name = send(template_method))
        render template_name and return
      end

      super
    end

    def ni_edit_template
      nil
    end

    def ni_index_template
      nil
    end

    def ni_new_template
      nil
    end

    def ni_show_template
      nil
    end

    def sign_in_url
      "/login"
    end

    def user_not_authorized
      flash[:alert] = "You are not authorized to perform this action."
      redirect_to(request.referer || root_path, status: :see_other)
    end
  end
end
