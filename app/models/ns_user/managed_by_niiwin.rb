#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsUser
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    included do
      include Clearance::User

      # Virtual attribute setter used only to allow temporarily saving the active flag state so that it is
      # rendered correctly in case of validation errors on forms; the real work is done in the interactions
      attr_writer :active
      has_many :ns_role_assignments, -> { where(state: "active") }, class_name: "NsRoleAssignment", foreign_key: :ns_user_id, inverse_of: :ns_user, dependent: :destroy

      # Dependency boundary

      has_many :ns_roles, through: :ns_role_assignments, source: :ns_role

      validates :email, presence: true
      validates :first_name, presence: true
      validates :last_name, presence: true
    end

    class_methods do
      def id_options_for_select
        order(first_name: :asc, last_name: :asc).map { |ns_user| [ns_user.display_name, ns_user.id] }
      end

      def ni_system_user_id
        find_by(email: Niiwin::NI_SYSTEM_USER_EMAIL)&.id
      end
    end

    # Virtual attribute getter returning truthy value if the user is "active", meaning they are allowed to
    # log-in to this app. Active in this context is a wrapper around the fact that they have an active
    # :app_user role
    def active
      # Default to true for new users and respect previous setting for rendering on failed validation forms
      return true if new_record? || @active

      has_active_core_niiwin_role?(:app_user)
    end

    # Returns the first active NsPermission that can be found for this user, starting with most recently
    # created ones.
    def any_ns_permission
      NsPermission
        .with_state(:active)
        .where(ns_role_id: ns_roles.pluck(:id))
        .order(created_at: :desc)
        .first
    end

    def display_name
      [first_name, last_name].compact.join(" ")
    end

    # @param ns_role_slug [String, Symbol] one of the core NsRole keys, e.g., :software_developer
    # @return [Boolean] true if self has active core NsRole assigned
    def has_active_core_niiwin_role?(ns_role_slug)
      ns_role_assignments
        .with_state("active")
        .where(ns_role_id: NsRole.where(ns_role_slug: ns_role_slug, core_niiwin_role: true))
        .exists?
    end

    # Returns true if self has the requested permission.
    # @param ni_resource_qualified_id [String] Example: "ns_data-ns_user"
    # @param ni_action [Symbol] the requested action
    def has_ns_permission_for?(ni_resource_qualified_id, ni_action)
      # Determine if any of the active assigned ns_roles has the required permission
      ns_role_assignments.with_state("active").any? { |ns_role_assignment|
        NsPermission
          .with_state("active")
          .with_ni_resource_qualified_id(ni_resource_qualified_id)
          .with_ni_action_id(ni_action)
          .with_ns_role_id(ns_role_assignment.ns_role_id)
          .exists?
      }
    end

    # @param ni_workspace_id [String]
    # @return [Boolean] true if self has an active NsRole in ni_workspace
    def has_ns_permission_for_ni_workspace_id?(ni_workspace_id)
      ns_role_assignments
        .with_state("active")
        .where(
          ns_role_id: NsPermission
                       .with_state("active")
                       .with_ni_workspace_id(ni_workspace_id)
                       .select("ns_permissions.ns_role_id")
        )
        .exists?
    end

    # Returns true if user has App Data Admin role
    def is_app_data_admin?
      has_active_core_niiwin_role?(:app_data_admin)
    end

    # Returns true if user has App Data Viewer role
    def is_app_data_viewer?
      has_active_core_niiwin_role?(:app_data_viewer)
    end

    # Returns true if user has AppDeveloper role
    def is_app_developer?
      has_active_core_niiwin_role?(:app_developer)
    end

    # Returns true if user has one of the AppDeveloper roles
    def is_app_or_sw_developer?
      is_app_developer? || is_software_developer?
    end

    # Returns true if user has App Policy Admin role
    def is_app_policy_admin?
      has_active_core_niiwin_role?(:app_policy_admin)
    end

    # Returns true if user has App Policy Viewer role
    def is_app_policy_viewer?
      has_active_core_niiwin_role?(:app_policy_viewer)
    end

    # Returns true if user has App User role
    def is_app_user?
      has_active_core_niiwin_role?(:app_user)
    end

    # Returns true if user has SoftwareDeveloper role
    def is_software_developer?
      has_active_core_niiwin_role?(:software_developer)
    end

    def prevent_xss_attrs
      [
        :email,
        :first_name,
        :last_name
      ]
    end
  end
end
