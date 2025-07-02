#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsPageBlock
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin

    included do
      serialize :data, coder: NiPostgresJsonbHashSerializer

      belongs_to :ns_page, class_name: "NsPage", foreign_key: :ns_page_id, inverse_of: :ns_page_blocks, optional: true
      has_many :resources, class_name: "NsPageBlockResource", foreign_key: :ns_page_block_id, inverse_of: :ns_page_block, dependent: :destroy

      validates :name, presence: true

      acts_as_list scope: [:ns_page_id, :parent_block_id]
    end

    def activedata
      block_type = ni_page_block_type_class.constantize.new
      @activedata ||= Chinuk::ActiveData.new(block_type, self)
    end

    def block_type_handler
      block_type = ni_page_block_type_class.constantize.new
      block_type.handler
    end

    # block_types.slug AS block_type_slug, block_types.name AS block_type_name')
    # Drop compatibility...
    def block_type_slug
      slug
    end

    def data_fields
      ni_page_block_type_class.constantize.new.data_fields
    end

    def is_datetime_block?
      block_type_handler == "datetime_block"
    end

    def legacy_json
      payload = {
        type: "block",
        id: id,
        blockTypeId: ni_page_block_type_id,
        slug: slug,
        name: name,
        dataTemplate: "",
        parentBlockId: parent_block_id
      }

      site = Site.first
      data = activedata.data_merged.each_with_object({}) do |(key, field), obj|
        field["default_value"] = site.languages.index_with { "" } if field["field_type"] == "wysiwyg"
        obj[key] = field
      end

      payload["data"] = data
      payload
    end

    def liquid_template
      File.read(liquid_template_path)
    end

    def liquid_template_path
      block_type = ni_page_block_type_class.constantize.new
      block_type.liquid_template_path
    end

    def ni_page_block_type_id
      ni_page_block_type_class.constantize.new.chinuk_id
    end

    def ni_page_block_type
      ni_page_block_type_class.constantize.new
    end

    def ns_cms_site
      NsCmsSite.current
    end

    def resource_files
      resources.collect { |r|
        if !r.resource.image? &&
            r.resource.content_type != "application/javascript" &&
            r.resource.content_type != "text/css"
          r.resource
        end
      }.compact
    end

    def resource_images
      resources.collect { |r| r.resource if r.resource.image? }.compact
    end

    def site
      ns_cms_site
    end

    def to_liquid
      Rails.logger.info("NiPageBlockDrop to_liquid")
      Niiwin::NiPageBlockDrop.new(self)
    end
  end
end
