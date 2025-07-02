#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsRoleAssignment
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    included do
      belongs_to :ns_role, class_name: "NsRole", foreign_key: :ns_role_id, inverse_of: :ns_role_assignments
      belongs_to :ns_user, class_name: "NsUser", foreign_key: :ns_user_id, inverse_of: :ns_role_assignments

      validates :ns_role, presence: true
      validates :ns_user, presence: true

      scope :with_state, ->(state) { where(state: state) }

      state_machine :state, initial: :active do
        state :active
        state :expired

        event :expire do
          transition active: :expired
        end
      end
    end

    def display_name
      [ns_role.display_name, ns_user.display_name].join(" -> ")
    end
  end
end
