#
# IMPORTANT:
#
# This file is managed by Niiwin. Do not modify the contents of this file directly. Use Niiwin App Structure instead.
#
class NsPageBlockResource
  module ManagedByNiiwin
    extend ActiveSupport::Concern
    include ::Niiwin::NiArModelMixin
    include NsCmsResourceMixin

    included do
      belongs_to :ns_page_block, class_name: "NsPageBlock", foreign_key: :ns_page_block_id, inverse_of: :resources, optional: true

      has_one_attached :resource do |attachable|
        attachable.variant :thumb, resize_to_limit: [150, 150]
      end
    end
  end
end
