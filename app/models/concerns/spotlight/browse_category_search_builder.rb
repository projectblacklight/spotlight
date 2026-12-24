# frozen_string_literal: true

module Spotlight
  # Enforce exhibit visibility for index queries
  module BrowseCategorySearchBuilder
    extend ActiveSupport::Concern

    included do
      self.default_processor_chain = %i[apply_browse_category_defaults] +
                                     default_processor_chain +
                                     %i[fix_up_browse_category_defaults fix_up_browse_category_queries]
    end

    # Adds a filter that excludes resources that have been marked as not-visible
    def apply_browse_category_defaults(solr_params)
      return unless current_browse_category

      saved_params = browse_category_search_builder.to_hash.except(:q)
      # A search within the category uses the default search field, not the saved one.
      saved_params = saved_params.except(:qf, :pf) if search_state.query_param.present?

      solr_params.merge!(saved_params)
    end

    def fix_up_browse_category_defaults(solr_params)
      return if current_browse_category.nil? || search_state.send(:sort_field_key).present?

      solr_params[:sort] = browse_category_search_builder.sort
    end

    def fix_up_browse_category_queries(solr_params)
      return unless current_browse_category

      query = browse_category_search_builder.to_hash[:q]

      solr_params.append_query(query) if query.present?

      # for a browse category formed from a saved search, the query syntax reads as two "must" values
      # e.g.  "json"=>{"query"=>{"bool"=>{"must"=>["savedsearchterm", "browsecategorysearchterm"]}}}}
      must_values = solr_params.dig(:json, :query, :bool, :must)

      return unless must_values&.any?

      # this type of query must be parsed by lucene to function
      solr_params[:defType] = 'lucene'

      must_values.map! do |q|
        next q unless q.is_a?(String)

        { edismax: { query: q, **(q == query ? saved_query_fields : {}) } }
      end
    end

    private

    def saved_query_fields
      browse_category_search_builder.to_hash.slice(:qf, :pf).to_h.symbolize_keys
    end

    def current_exhibit
      blacklight_config.current_exhibit
    end

    def current_browse_category
      return unless current_exhibit && search_state.params[:browse_category_id].present?

      @current_browse_category ||= current_exhibit.searches.find(search_state.params[:browse_category_id])
    end

    def browse_category_search_builder
      @browse_category_search_builder ||= begin
        search_builder = self.class.new(@processor_chain, @scope)
        search_builder.with(search_state.reset(current_browse_category.query_params))
      end
    end
  end
end
