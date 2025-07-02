#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
module NsData
  class BaseController
    module ManagedByNiiwin
      extend ActiveSupport::Concern

      included do
        helper Niiwin::Engine.helpers
        before_action { |_controller| @current_ni_workspace = ::Niiwin::NiWorkspace.find(:ns_data) }
        layout :ni_layout
      end

      def start_page
        authorize([:ns_data, :base])
        @ni_resources = @current_ni_workspace.ni_resources
        @favorited_ni_resources, @regular_ni_resources = @ni_resources.partition(&:is_favorite?)
        respond_to do |format|
          format.html { render ni_workspace_start_page_template }
        end
      end

      protected

      # Returns the name of the layout to use for this controller's views.
      def ni_layout
        "niiwin"
      end

      # Points to the view file for a specific workspace's start_page page, e.g. /ns_data
      def ni_workspace_start_page_template
        @custom_view_file = File.file?(File.join("app", "views", "ns_data", "base", "start_page.html.haml"))
        @custom_view_file ? "ns_data/base/start_page" : "niiwin/ni_workspaces/default_start_page"
      end

      def params_to_hash
        # TODO: This is stripping out empty arrays, we want them all!
        @params_to_hash ||= begin
          # convert to a hash and stringify all the keys
          param_hash = params.to_unsafe_h.deep_stringify_keys

          # snake_case keys that might be camelCased
          param_hash = param_hash.deep_transform_keys { |key| key.to_s.underscore }

          # add the 'site' param if not set
          param_hash["site"] ||= param_hash["site_id"]

          param_hash
        end
      end
    end
  end
end
