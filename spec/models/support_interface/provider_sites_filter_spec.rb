require 'rails_helper'

RSpec.describe SupportInterface::ProviderSitesFilter do
  let(:provider) { create(:provider) }
  let(:site1) { create(:site, provider:, name: 'Site 1', code: 'S1', postcode: 'AB1 2CD') }
  let(:site2) { create(:site, provider:, name: 'Site 2', code: 'S2', postcode: 'AB3 4EF') }
  let(:site3) { create(:site, provider:, name: 'Site 3', code: 'S3', postcode: 'AB5 6GH') }
  let(:site_1_course_1) { build(:course, :full_time, provider:, recruitment_cycle_year: RecruitmentCycleTimetable.current_year) }
  let(:site_1_course_2) { build(:course, :full_time, provider:, recruitment_cycle_year: RecruitmentCycleTimetable.previous_year) }
  let(:site_2_course_1) { build(:course, :full_time, provider:, recruitment_cycle_year: RecruitmentCycleTimetable.current_year) }
  let(:site_3_course_1) { build(:course, :full_time, provider:, recruitment_cycle_year: RecruitmentCycleTimetable.next_year) }
  let(:site_1_course_option_1) { create(:course_option, course: site_1_course_1, site: site1) }
  let(:site_1_course_option_2) { create(:course_option, course: site_1_course_2, site: site1) }
  let(:site_2_course_option_1) { create(:course_option, course: site_2_course_1, site: site2) }
  let(:site_3_course_option_1) { create(:course_option, course: site_3_course_1, site: site3) }
  let(:random_site) { create(:course_option).site }

  before do
    site_1_course_option_1
    site_1_course_option_2
    site_2_course_option_1
    site_3_course_option_1
  end

  describe '#filter_records' do
    it 'filters by recruitment cycle' do
      filter = described_class.new(params: { recruitment_cycle: [RecruitmentCycleTimetable.current_year.to_s] })
      filtered_sites = filter.filter_records(provider.sites)

      expect(filtered_sites).to contain_exactly(site1, site2)
    end

    context 'when multiple recruitment cycles are selected' do
      it 'returns sites that have courses in any of the selected recruitment cycles' do
        filter = described_class.new(params: { recruitment_cycle: [RecruitmentCycleTimetable.current_year.to_s, RecruitmentCycleTimetable.previous_year.to_s] })
        select_attributes = [
          'sites.id',
          'sites.name',
          'sites.code',
          'sites.address_line1',
          'sites.address_line2',
          'sites.address_line3',
          'sites.address_line4',
          'sites.postcode',
          'courses.recruitment_cycle_year',
        ]
        filtered_sites = filter.filter_records(
          provider.sites.joins(:courses).select(*select_attributes).order('courses.recruitment_cycle_year DESC', 'sites.name'),
        )

        response = Site.where(id: [site1.id, site2.id]).joins(:courses).where(courses: { recruitment_cycle_year: [RecruitmentCycleTimetable.current_year, RecruitmentCycleTimetable.previous_year] }).select(
          *select_attributes,
        )
        expect(filtered_sites).to match_array(response)
        expect(filtered_sites.size).to eq(3)
        expect(filtered_sites.pluck(:id).uniq).to contain_exactly(site1.id, site2.id)
      end
    end

    it 'filters by name' do
      filter = described_class.new(params: { name: 'Site 1' })
      filtered_sites = filter.filter_records(provider.sites)

      expect(filtered_sites).to contain_exactly(site1)
    end

    it 'filters by code' do
      filter = described_class.new(params: { code: 'S2' })
      filtered_sites = filter.filter_records(provider.sites)

      expect(filtered_sites).to contain_exactly(site2)
    end

    it 'filters by postcode' do
      filter = described_class.new(params: { postcode: 'AB5' })
      filtered_sites = filter.filter_records(provider.sites)

      expect(filtered_sites).to contain_exactly(site3)
    end

    it 'applies multiple filters together' do
      filter = described_class.new(params: { recruitment_cycle: [RecruitmentCycleTimetable.current_year.to_s], name: 'Site 2' })
      filtered_sites = filter.filter_records(provider.sites)

      expect(filtered_sites).to contain_exactly(site2)
    end
  end
end
