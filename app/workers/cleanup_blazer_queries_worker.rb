class CleanupBlazerQueriesWorker < ApplicationJob
  queue_as :low_priority

  retry_on StandardError, attempts: 3

  def perform
    Blazer::Query.where.missing(:dashboards).destroy_all
    recently_run_query_ids = Blazer::Audit.where('created_at >= ?', 18.months.ago).pluck(:query_id).uniq
    Blazer::Query.where.not(id: recently_run_query_ids).destroy_all
  end
end
