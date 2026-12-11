# frozen_string_literal: true

module Spotlight
  # Allows component addition to exhibit navbar
  class ExhibitNavbarComponent < ViewComponent::Base
    renders_one :prepend_to_search_bar

    def search_bar
      search_component.new(
        url: helpers.search_action_url,
        advanced_search_url: helpers.search_action_url(action: 'advanced_search'),
        params: helpers.search_state.params_for_search.except(:qt),
        autocomplete_path: suggest_index_catalog_path,
        # Override Blacklight 9's default classes (search-query-form col-md-12 col-lg-8); col-lg-8 squeezes the form in the navbar
        classes: %w[search-query-form]
      )
    end

    def search_component
      helpers.blacklight_config&.view_config(helpers.document_index_view_type)&.search_bar_component || Blacklight::SearchBarComponent
    end
  end
end
