#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsRoute
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    PERMANENT_REDIRECT_STATUS = "permanent"
    REDIRECT_STATUSES = %w[permanent temporary].freeze

    REDIRECT_ACTION = "redirect"
    RENDER_ACTION = "render"
    RENDER_NI_WORKSPACE_ROOT_ACTION = "render_ni_workspace_root"
    VALID_ACTIONS = [REDIRECT_ACTION, RENDER_ACTION, RENDER_NI_WORKSPACE_ROOT_ACTION].freeze

    included do
      has_closure_tree dependent: :nullify, name_column: :path, order: "position", numeric_order: true

      before_validation :sanitze_attrs!

      belongs_to :redirect_to_ns_route, class_name: "NsRoute", foreign_key: :redirect_to_ns_route_id, inverse_of: :redirecting_ns_routes, optional: true
      belongs_to :render_ns_page, class_name: "NsPage", foreign_key: :render_ns_page_id, inverse_of: :ns_routes, optional: true
      has_many :redirecting_ns_routes, class_name: "NsRoute", foreign_key: :redirect_to_ns_route_id, inverse_of: :redirect_to_ns_route, dependent: :restrict_with_exception

      validates :action, presence: true

      validate :valid_action_and_related_params
      validate :valid_path

      scope :with_action, ->(action) {
        raise "Invalid action #{action.inspect}" unless VALID_ACTIONS.include?(action.to_s)
        where(action: action)
      }

      accepts_nested_attributes_for :render_ns_page

      delegate :display_name, to: :ni_workspace, prefix: true # def ni_workspace_display_name
      delegate :display_name, to: :redirect_to_ns_route, prefix: true # def redirect_to_ns_route_display_name
      delegate :display_name, to: :render_ns_page, prefix: true # def render_ns_page_display_name
    end

    class_methods do
      # @param fullpath [String] the request URL's path. May include fragment and querystring: "stories/17#footer?test=true"
      # @return [NsRoute, nil]
      def find_by_fullpath(fullpath)
        # Remove querystring and fragment
        sanitzed_path = fullpath.to_s.split(/[#?]/).first.strip
        path_segments = sanitzed_path.split("/").compact_blank
        # Use ClosureTree's find_by_path method. Note: In order to find descendants of nu_public's root we have to prepend
        # an empty string segment. We check in nu_public first since that is more likely to occur.
        find_by_path([""] + path_segments) || find_by_path(path_segments)
      end

      # @param [String, Symbol] the NiWorkspace's id, e.g., :nu_public
      # @return [NsRoute] the root route for the NiWorkspace with ni_workspace_id
      def find_root_for_ni_workspace(ni_workspace_id)
        find_by(root_for_ni_workspace_id: ni_workspace_id)
      end

      def id_options_for_select
        roots
          .flat_map { |e| e.self_and_descendants }
          .map { |e| [e.materialized_path(leading_slash: true), e.id] }
      end

      def parent_id_options_for_select
        id_options_for_select
      end

      def redirect_status_options_for_select
        REDIRECT_STATUSES.map { |e| [e.humanize, e] }
      end
    end

    # @return [Boolean] true if self belongs to the `nu_public` NiWorkspace
    def belongs_to_nu_public_ni_workspace?
      Niiwin::NiWorkspace.is_nu_public?(ni_workspace_id)
    end

    def display_action
      action.humanize
    end

    def display_action_verbose
      case action
      when REDIRECT_ACTION
        [
          display_redirect_status,
          "Redirect to",
          display_redirect_target_type
        ].join(" ")
      when RENDER_ACTION
        "Render Page"
      when RENDER_NI_WORKSPACE_ROOT_ACTION
        "Render Workspace Root"
      else
        raise "Handle this: #{inspect}"
      end
    end

    # @return [String] a name suitable for identifying self in the UI
    def display_name
      materialized_path(leading_slash: true)
    end

    def display_redirect_status
      return nil unless is_redirect?

      case redirect_status
      when "permanent"
        "Permanent (301)"
      when "temporary"
        "Temporary (302)"
      else
        raise "Handle this: #{redirect_status.inspect}"
      end
    end

    def display_redirect_target_type
      return nil unless is_redirect?

      if redirect_to_ns_route_id.present?
        "Route"
      elsif redirect_to_url.present?
        "URL"
      else
        raise "Handle this: #{inspect}"
      end
    end

    def display_redirect_to_url
      redirect_to_url
    end

    def display_root_for_ni_workspace
      root_for_ni_workspace&.display_name
    end

    def full_path
      materialized_path(leading_slash: true)
    end

    def is_redirect?
      action == REDIRECT_ACTION
    end

    def is_render?
      action == RENDER_ACTION
    end

    def is_render_ni_workspace_root?
      action == RENDER_NI_WORKSPACE_ROOT_ACTION
    end

    # @return [Boolean] true if self is the root route for the nu_public NiWorkspace
    def is_root_route_for_nu_public?
      Niiwin::NiWorkspace.is_nu_public?(root_for_ni_workspace_id)
    end

    def legacy_json
      {
        "type" => "redirect",
        "id" => id,
        "url" => path,
        "page_id" => render_ns_page_id,
        "site_id" => 0
      }
    end

    # @return [String] the full URL path for self, e.g., "member_portal/welcome".
    def materialized_path(leading_slash: false)
      (leading_slash ? "/" : "") + ancestry_path.compact_blank.join("/")
    end

    # @return [NiWorkspace] the NiWorkspace self is associated with.
    def ni_workspace
      Niiwin::NiWorkspace.find(ni_workspace_id)
    end

    # @return [NiWorkspace] the NiWorkspace self is associated with.
    def ni_workspace_id
      root_or_self.root_for_ni_workspace_id
    end

    # @return [Array] depending on how the redirect target is specified, a string URL, or redirect params
    def redirect_arguments
      status_code = case redirect_status
      when "permanent"
        301
      when "temporary"
        302
      else
        raise "Handle this: #{redirect_status.inspect}"
      end
      if redirect_to_ns_route_id.present?
        [redirect_to_ns_route.materialized_path(leading_slash: true), status: status_code]
      elsif redirect_to_url.present?
        [redirect_to_url, status: status_code]
      else
        raise "Handle this: #{inspect}"
      end
    end

    def root_for_ni_workspace
      return nil if root_for_ni_workspace_id.blank?

      Niiwin::NiWorkspace.find(root_for_ni_workspace_id)
    end

    def root_or_self
      root || self
    end

    # Sanitizes attributes before validations
    def sanitze_attrs!
      self.action = action.to_s.strip.downcase.presence
      self.path = path.to_s.strip.downcase # Don't .presence since empty string is required for nu_public root
      self.redirect_status = redirect_status.to_s.strip.downcase.presence
      self.redirect_to_url = redirect_to_url.to_s.strip.presence
      self.root_for_ni_workspace_id = root_for_ni_workspace_id.to_s.strip.downcase.presence
    end

    def valid_action_and_related_params
      validates_with(ActiveModel::Validations::InclusionValidator, attributes: [:action], in: VALID_ACTIONS)
      # TODO: Validate that the matching arg for the action is given and valid
      # redirect_to_route: Must start with "/" or with protocol
      case action
      when REDIRECT_ACTION
        validates_with(ActiveModel::Validations::PresenceValidator, attributes: [:redirect_status])
        if redirect_to_ns_route_id.blank? && redirect_to_url.blank?
          errors.add(:base, "One of :redirect_to_ns_route_id or :redirect_to_url must be provided for redirects")
        end
        if redirect_to_url.present?
          validates_with(
            ActiveModel::Validations::FormatValidator,
            attributes: [:redirect_to_url],
            message: "must be a valid absolute or relative URL that starts with http(s):// or /",
            with: /\A(https?:\/\/|\/)[\-a-zA-Z0-9@:%._+~#?&\/=]+/
          )
        end
      when RENDER_ACTION
        if render_ns_page_id.blank? && render_ns_page.blank?
          errors.add(:render_ns_page_id, "is required for the render action")
        end
      when RENDER_NI_WORKSPACE_ROOT_ACTION
        if root_for_ni_workspace_id.blank?
          errors.add(:root_for_ni_workspace_id, "is required for the 'Render workspace root' action")
        end
      else
        # Nothing to do. An invalid action will be caught in the first validation above.
      end
    end

    # Validation helper for path attribute. At this point the path value has already been sanitized in a before callback.
    def valid_path
      # The "niiwin" root level path is reserved. However, it is allowed in descendant routes.
      validates_with(ActiveModel::Validations::ExclusionValidator, attributes: [:path], in: %w[niiwin]) if root?
      # We limit paths to a reasonable length. There is no hard technical limit here.
      validates_with(ActiveModel::Validations::LengthValidator, attributes: [:path], maximum: 100)
      # Validate path format
      if is_root_route_for_nu_public?
        # Validate that nu_public's root path is empty string
        errors.add(:path, "must be empty string for public Workspace") unless path == ""
      else
        # All other paths need to be non-blank and comply with format rules
        validates_with(ActiveModel::Validations::PresenceValidator, attributes: [:path])
        validates_with(
          ActiveModel::Validations::FormatValidator,
          attributes: [:path],
          message: "only allows lowercase letters, digits, underscores, hyphens, and optional leading colon",
          with: /\A:?[a-z0-9_\-]*\z/
        )
      end
      # Validate uniqueness
      # Each route segment has to be unique in the scope of `NsRoute#parent_id`.
      # Exception: Each child NsRoute (depth 1) in the `nu_public` NiWorkspace has to be unique among root NsRoutes
      # (depth 0) and vice versa. Example: If we have an NsRoute `about` in the `nu_public` NiWorkspace (depth 1), then
      # we can't have an NiWorkspace with path segment `about` (depth 0).
      if is_root_route_for_nu_public?
        # This is the root route for the nu_public NiWorkspace. It is globally unique (empty string)
        validates_with(ActiveRecord::Validations::UniquenessValidator, attributes: [:path])
        # TODO: Validate that path is blank!
      elsif (!belongs_to_nu_public_ni_workspace? && root?) || (belongs_to_nu_public_ni_workspace? && depth == 1)
        # This is
        #   - A **root** NsRoute for any of the non `nu_public` NiWorkspaces OR
        #   - A **child** NsRoute in the `nu_public` NiWorkspace.
        # They need to to be tested against each other for uniqueness
        same_path_on_other_root_ns_route_exists = NsRoute
          .roots
          .where.not(id: id, root_for_ni_workspace_id: Niiwin::NiWorkspace::NU_PUBLIC_ID)
          .where(path: path)
          .exists?
        if same_path_on_other_root_ns_route_exists
          errors.add(:path, "has already been taken")
        else
          # TODO: Update the query below to retrieve the ni_workspace_id via the tree, not an explicit attribute!
          # same_path_on_nu_public_child_ns_route_exists = NsRoute
          #   .find_all_by_generation(1)
          #   .where(ni_workspace_id: Niiwin::NiWorkspace::NU_PUBLIC_ID, path: path)
          #   .where.not(id: id)
          #   .exists?
          # errors.add(:path, "has already been taken") if same_path_on_nu_public_child_ns_route_exists
        end
      else
        # All others need to be unique in the parent scope
        validates_with(ActiveRecord::Validations::UniquenessValidator, attributes: [:path], case_sensitive: false, scope: :parent_id)
      end
    end

    def prevent_xss_attrs
      [
        :action,
        :parent_id,
        :path,
        :redirect_status,
        :redirect_to_url,
        :root_for_ni_workspace_id
      ]
    end
  end
end
