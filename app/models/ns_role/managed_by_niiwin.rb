#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsRole
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    included do
      has_many :ns_permissions, class_name: "NsPermission", foreign_key: :ns_role_id, inverse_of: :ns_role, dependent: :destroy
      has_many :ns_role_assignments, class_name: "NsRoleAssignment", foreign_key: :ns_role_id, inverse_of: :ns_role, dependent: :destroy

      # Dependency boundary

      has_many :ns_users, through: :ns_role_assignments, source: :ns_user

      validates :name, presence: true

      validates :ns_role_slug, presence: true, if: ->(record) { record.core_niiwin_role? }
    end

    class_methods do
      def id_options_for_select
        order(name: :asc).map { |ns_role| [ns_role.display_name, ns_role.id] }
      end
    end

    def display_name
      name.presence || "N/A"
    end

    # Returns true if self is a core role.
    def is_core?
      core_niiwin_role?
    end

    def prevent_xss_attrs
      [
        :description,
        :name,
        :ns_role_slug
      ]
    end
  end
end
