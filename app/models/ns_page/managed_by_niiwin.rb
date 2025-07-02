#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsPage
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin
    include ::PgSearch::Model

    HIDDEN = "hidden"
    PUBLISHED = "published"

    included do
      serialize :theme_config, coder: NiPostgresJsonbHashSerializer

      has_many :ns_page_blocks, ->(record) { order(position: :asc) }, class_name: "NsPageBlock", foreign_key: :ns_page_id, inverse_of: :ns_page, dependent: :destroy
      has_many :ns_routes, class_name: "NsRoute", foreign_key: :render_ns_page_id, inverse_of: :render_ns_page, dependent: :destroy
      has_many :resources, class_name: "NsPageResource", foreign_key: :ns_page_id, inverse_of: :ns_page, dependent: :destroy

      validates :name, presence: true

      acts_as_list scope: :parent_id

      broadcasts_refreshes :ns_page

      pg_search_scope :search_content_and_title,
        against: {name: "A", description: "B"},
        using: {
          tsearch: {
            highlight: {
              StartSel: "%%SEARCH_HIGHLIGHT_START%%",
              StopSel: "%%SEARCH_HIGHLIGHT_END%%",
              FragmentDelimiter: "%%SEARCH_DELIMITER%%",
              MaxWords: 30,
              MinWords: 30,
              ShortWord: 1,
              HighlightAll: true,
              MaxFragments: 10
            }
          }
        }
    end

    class_methods do
      def id_options_for_select
        order(name: :asc).map { |ns_page| [ns_page.display_name, ns_page.id] }
      end

      def root
        where(parent_id: nil, position: 1).first
      end
    end

    def activedata
      page_type = ni_page_type_class.constantize.new
      @activedata ||= Chinuk::ActiveData.new(page_type, self)
    end

    def base_theme_config
      fields = ni_page_type_class.constantize.new.data_fields
      val = {}
      fields.each { |k, v| val[k] = v["default_value"] }
      val
    end

    def basename
      ni_page_type_class.constantize.new.basename
    end

    def children
      NsPage.where(parent_id: id).order(:position)
    end

    def data
      theme_config
    end

    def data_fields
      ni_page_type_class.constantize.new.data_fields
    end

    def default_child_ni_page_type_id
      default_child_ni_page_type_class.constantize.new.chinuk_id
    end

    def display_name
      name
    end

    def has_parent?
      parent_id.present?
    end

    # this will need to be handled by the ns_route logic and permissions
    def hidden?
      return true if visibility == "hidden"
      published_at.nil?
    end

    # TODO: Can we refactor this with #hidden?
    def is_visible?
      ActiveRecord::Type::Boolean.new.cast(visibility)
    end

    def items_per_page
      # TODO: we might want to remap this out of the active data accessor, also need to decide on default per page logic and if we will allow overriding via query param
      10 || activedata.get("chinuk_items_per_page").value.to_i
    end

    def legacy_json
      legacy_json_base_hash
    end

    def legacy_object_json
      hash = legacy_json_base_hash
      hash["data"] = activedata.data_merged
      hash["siteId"] = 8656 # We will need to remove this when we port it fully to use niiwin app configuration, I am not sure if the editor uses this for anything meaningful atm
      hash["description"] = ""
      hash
    end

    def liquid_template
      File.read(liquid_template_path)
    end

    def liquid_template_path
      ni_page_type_class.constantize.new.liquid_template_path
    end

    def ni_page_type
      ni_page_type_class.constantize.new
    end

    def ni_page_type_id
      ni_page_type_class.constantize.new.chinuk_id
    end

    def ni_page_type_legacy_json
      ni_page_type_class.constantize.new.legacy_json
    end

    def ns_cms_site
      NsCmsSite.current
    end

    def page_name
      URI(path).path.split("/").last
    end

    def parent
      NsPage.where(id: parent_id).first
    end

    # TODO: replace this once we have the ns_route logic built
    def path
      ns_route = NsRoute.find_by_render_ns_page_id(id)
      Rails.logger.info("NS PAGE PATH: #{ns_route&.full_path}")
      ns_route&.full_path
    end

    def published?
      return false if visibility == "hidden"
      !published_at.nil?
    end

    def render_html(render_params:)
      Niiwin::NiCms::Render::NsPage.run!(render_params)
    end

    def resource_files
      resources.collect { |r| r.resource unless r.resource.image? }.compact
    end

    def resource_images
      resources.collect { |r| r.resource if r.resource.image? }.compact
    end

    def site
      ns_cms_site
    end

    def slug
      page_name
    end

    def to_liquid
      Rails.logger.info("nspage to_liquid")
      Niiwin::NiPageDrop.new(self)
    end

    def update_data(data)
      # for each key and value, get the data type from the data_fields, then update the value in the theme_config hash converting it where necessary based upon the data type
      data.each do |key, value|
        theme_config[key] = case data_fields[key]["field_type"]
        when "boolean"
          ActiveRecord::Type::Boolean.new.cast(value)
        when "string"
          value
        when "images"
          value
        when "files"
          value
        else
          value
        end
      end
    end

    private

    def legacy_json_base_hash
      {
        type: "page",
        id: id,
        slug: page_name,
        name: name,
        path: path,
        publishedAt: published_at.to_i,
        visibility: published?,
        parentId: parent_id,
        webpageTypeId: ni_page_type_id,
        defaultChildWebpageTypeId: default_child_ni_page_type_id
      }
    end

    def prevent_xss_attrs
      [
        :name
      ]
    end
  end
end
