#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
module NuPublic
  class BasePolicy
    module ManagedByNiiwin
      def index?
        user&.has_ns_permission_for_ni_workspace_id?("nu_public") ||
          edit?
      end

      def edit?
        user&.is_app_or_sw_developer?
      end

      def start_page?
        index?
      end
    end
  end
end
