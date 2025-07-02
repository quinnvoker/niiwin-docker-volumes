#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsPermission
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    UI_ACTIONS = {
      index: {
        display_name: "List",
        ni_action_ids: ["index"]
      },
      show: {
        display_name: "Details",
        ni_action_ids: ["show"]
      },
      create: {
        display_name: "Create",
        ni_action_ids: ["new", "create"]
      },
      update: {
        display_name: "Update",
        ni_action_ids: ["edit", "update"]
      },
      destroy: {
        display_name: "Delete",
        ni_action_ids: ["destroy"]
      }
    }.freeze

    included do
      belongs_to :ns_role, class_name: "NsRole", foreign_key: :ns_role_id, inverse_of: :ns_permissions

      validates :ni_resource_id, presence: true
      validates :ns_role, presence: true

      scope :with_ns_role_id, ->(ns_role_id) { where(ns_role_id: [*ns_role_id]) }
      scope :with_ni_action_id, ->(ni_action_id) {
        # Check if ni_action_id is contained in NsPermission's ni_action_ids
        where("ni_action_ids @> ?", ni_action_id.to_json)
      }
      scope :with_ni_resource_qualified_id, ->(ni_resource_qualified_id) {
        ni_workspace_id, ni_resource_id = Niiwin::NiResource.qualified_id_splitter(ni_resource_qualified_id)
        where(
          ni_workspace_id: ni_workspace_id,
          ni_resource_id: ni_resource_id
        )
      }
      scope :with_ni_workspace_id, ->(ni_workspace_id) { where(ni_workspace_id: [*ni_workspace_id]) }
      scope :with_state, ->(state) { where(state: [*state]) }

      state_machine :state, initial: :active do
        state :active
        state :expired

        event :expire do
          transition active: :expired
        end
      end

      delegate :display_name, to: :ns_role, prefix: true # ns_role_display_name
      delegate :display_name, to: :ni_resource, prefix: true # ni_resource_display_name
      delegate :display_name, to: :ni_workspace, prefix: true # ni_workspace_display_name
    end

    class_methods do
      # @param ns_user [NsUser]
      # @return [Hash] with attributes nested like so: [ni_workspace, ni_resource, ns_role]
      def bulk_data(ns_user)
        with_state(:active).includes(:ns_role).find_each.each_with_object({}) { |ns_permission, o|
          ni_workspace = Niiwin::NiWorkspace.find(ns_permission.ni_workspace_id)
          ni_resource_qualified_id = Niiwin::NiResource.qualified_id_joiner(
            ni_workspace.id,
            ns_permission.ni_resource_id
          )
          ni_resource = Niiwin::NiResource.find(ni_resource_qualified_id)
          ns_role = ns_permission.ns_role
          o[ni_workspace.id] ||= {
            id: ni_workspace.id.to_s,
            display_name: ni_workspace.display_name,
            ni_resources: {}
          }
          if ni_resource
            o[ni_workspace.id][:ni_resources][ni_resource.id] ||= {
              id: ni_resource.id.to_s,
              display_name: ni_resource.display_name(:plural),
              ns_roles: {}
            }
            o[ni_workspace.id][:ni_resources][ni_resource.id][:ns_roles][ns_role.id] = {
              id: ns_role.id.to_s,
              display_name: ns_role.display_name,
              ui_action_ids: ns_permission.ui_action_ids,
              permission_to_modify: Pundit.policy(ns_user, [:niiwin, :ni_access_control, ns_permission]).edit?
            }
          end
        }.deep_stringify_keys
      end

      # @param ui_action_id [String, Symbol] the ui_action id, see UI_ACTIONS keys for options.
      # @return [Array<Symbol>] an array with the corresponding ni_action_ids.
      def convert_ui_action_id_to_ni_action_ids(ui_action_id)
        (UI_ACTIONS[ui_action_id.to_sym] || {})[:ni_action_ids] || []
      end

      # @param ni_action_ids [Array<String, Symbol>] an array of RAILS_REST_ACTION_NAMES
      # @return [Symbol] the corresponding ui_action id. NOTE: All mapped ni_action_ids must be present!
      def convert_ni_action_ids_to_ui_action_id(ni_action_ids)
        ni_action_id_strings = ni_action_ids.map(&:to_s)
        (UI_ACTIONS.detect { |_k, v| v[:ni_action_ids] == ni_action_id_strings } || []).first
      end
    end

    def display_name
      [ni_workspace.display_name, ni_resource.display_name(:plural), ns_role.display_name].join(" / ")
    end

    def display_time_limit
      case [starts_at.present?, ends_at.present?]
      when [false, false]
        "N/A"
      when [true, false]
        "after #{starts_at}"
      when [false, true]
        "before #{ends_at}"
      when [true, true]
        "between #{starts_at} and #{ends_at}"
      else
        raise "Handle this: #{inspect}"
      end
    end

    def ni_action_display_names
      ni_actions.map(&:display_name).to_sentence
    end

    def ni_actions
      ni_resource_actions = ni_resource.ni_actions
      ni_action_ids.map { |ni_action_id|
        ni_resource_actions.detect { |ni_resource_action|
          ni_resource_action.id.to_s == ni_action_id
        }
      }.compact
    end

    def ni_workspace
      Niiwin::NiWorkspace.find(ni_workspace_id)
    end

    # Used by NiWorkspace.ni_workspace_and_resource_id_options_for_select
    def ni_resource_qualified_id
      [ni_workspace_id, ni_resource_id].join(Niiwin::NiTableAttribute::QUALIFIED_ID_JOINER)
    end

    def ni_resource
      ni_workspace.ni_resources.detect { |ni_resource| ni_resource.id.to_s == ni_resource_id }
    end

    # Maps ni_action_ids (very technical) to ui_action_ids (user friendly)
    # @return [Array<String>]
    def ui_action_ids
      ns_permission_ni_action_id_strings = ni_action_ids.map(&:to_s)
      UI_ACTIONS
        .find_all { |_ui_action_id, ui_action_attrs|
          # NsPermission's assigned ni_action_ids contain all of ui_action's ni_action_ids
          (ui_action_attrs[:ni_action_ids] - ns_permission_ni_action_id_strings).empty?
        }
        .map { |k, _v| k.to_s }
    end

    def prevent_xss_attrs
      [
        :ni_resource_id,
        :ni_workspace_id
      ]
    end
  end
end
