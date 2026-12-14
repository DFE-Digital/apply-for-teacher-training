module SupportInterface
  class ProviderSitesFilter
    include FilterParamsHelper

    attr_reader :applied_filters

    def initialize(params:)
      @applied_filters = compact_params(params)
    end

    def filters
      [
        {
          type: :checkboxes,
          heading: 'Recruitment cycle',
          name: 'recruitment_cycle',
          options: RecruitmentCycleTimetable.years_visible_in_support.sort.reverse.map do |year|
            {
              value: year,
              label: year,
              checked: applied_filters[:recruitment_cycle]&.include?(year.to_s) || false,
            }
          end,
        },
        {
          type: :search,
          heading: 'Name',
          value: applied_filters[:name],
          name: 'name',
        },
        {
          type: :search,
          heading: 'Code',
          value: applied_filters[:code],
          name: 'code',
        },
        {
          type: :search,
          heading: 'Postcode',
          value: applied_filters[:postcode],
          name: 'postcode',
        },
      ]
    end

    def filter_records(sites)
      sites = sites.for_recruitment_cycle_years(applied_filters[:recruitment_cycle]) if applied_filters[:recruitment_cycle].present?
      sites = sites.where('sites.postcode ILIKE ?', "%#{applied_filters[:postcode]}%") if applied_filters[:postcode].present?
      sites = sites.where('sites.name ILIKE ?', "%#{applied_filters[:name]}%") if applied_filters[:name].present?
      sites = sites.where('sites.code ILIKE ?', "%#{applied_filters[:code]}%") if applied_filters[:code].present?

      sites
    end
  end
end
