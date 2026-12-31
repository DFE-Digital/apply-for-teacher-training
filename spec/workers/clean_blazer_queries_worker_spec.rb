require 'rails_helper'

RSpec.describe CleanupBlazerQueriesWorker do
  let(:support_user) { create(:support_user) }

  it 'queues the job' do
    expect {
      described_class.perform_later
    }.to have_enqueued_job(described_class).on_queue('low_priority')
  end

  it 'deletes blazer queries older than 18 months' do
    dashboard = Blazer::Dashboard.create(name: 'Test Dashboard', creator: support_user)
    query_8 = Blazer::Query.create(name: 'Run 8 months ago', statement: 'SELECT 1', creator: support_user)
    query_12 = Blazer::Query.create(name: 'Run 12 months ago', statement: 'SELECT 1', creator: support_user)
    query_18 = Blazer::Query.create(name: 'Run 18 months ago', statement: 'SELECT 1', creator: support_user)
    query_20 = Blazer::Query.create(name: 'Run 20 months ago', statement: 'SELECT 1', creator: support_user)
    _query_8_audit = Blazer::Audit.create(query: query_8, user: support_user, statement: 'SELECT 1', created_at: 8.months.ago)
    _query_12_audit = Blazer::Audit.create(query: query_12, user: support_user, statement: 'SELECT 1', created_at: 12.months.ago)
    _query_18_audit = Blazer::Audit.create(query: query_18, user: support_user, statement: 'SELECT 1', created_at: 18.months.ago - 1.hour)
    _query_20_audit = Blazer::Audit.create(query: query_20, user: support_user, statement: 'SELECT 1', created_at: 20.months.ago)

    [query_8, query_12, query_18, query_20].each do |query|
      Blazer::DashboardQuery.create(dashboard:, query:)
    end

    described_class.new.perform

    expect(Blazer::Query.exists?(query_8.id)).to be true
    expect(Blazer::Query.exists?(query_12.id)).to be true
    expect(Blazer::Query.exists?(query_18.id)).to be false
    expect(Blazer::Query.exists?(query_20.id)).to be false
  end

  it 'deletes blazer queries that are not associated with a dashboard' do
    query_1 = Blazer::Query.create(name: 'Query 1', statement: 'SELECT 1', creator: support_user)
    query_2 = Blazer::Query.create(name: 'Query 2', statement: 'SELECT 1', creator: support_user)
    _query_1_audit = Blazer::Audit.create(query: query_1, user: support_user, statement: 'SELECT 1', created_at: 1.month.ago)
    _query_2_audit = Blazer::Audit.create(query: query_2, user: support_user, statement: 'SELECT 1', created_at: 1.month.ago)
    dashboard = Blazer::Dashboard.create(name: 'Test Dashboard', creator: support_user)
    Blazer::DashboardQuery.create(dashboard:, query: query_2)

    described_class.new.perform

    expect(Blazer::Query.exists?(query_1.id)).to be false
    expect(Blazer::Query.exists?(query_2.id)).to be true
  end
end
