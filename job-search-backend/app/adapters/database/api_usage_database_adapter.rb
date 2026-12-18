# ActiveRecord-backed implementation of UsageMeterPort, scoped to one account.
# Days are counted in USAGE_TIME_ZONE (default Australia/Sydney), so the
# allowance resets at local midnight.
class ApiUsageDatabaseAdapter
  include UsageMeterPort

  def initialize(user_id:, time_zone: ENV.fetch("USAGE_TIME_ZONE", "Australia/Sydney"), clock: -> { Time.current })
    @user_id = user_id
    @time_zone = time_zone
    @clock = clock
  end

  # One INSERT ... ON CONFLICT: the first use today inserts a count of 1; later
  # ones add 1 only while the count is under the limit. No row comes back when
  # the limit is reached, so the check and the count can't race.
  def consume(kind:, limit:)
    return false if limit <= 0

    sql = ApiUsage.sanitize_sql_array([<<~SQL.squish, @user_id, kind.to_s, today, limit])
      INSERT INTO api_usages (user_id, kind, day, count) VALUES (?, ?, ?, 1)
      ON CONFLICT (user_id, kind, day) DO UPDATE SET count = api_usages.count + 1
      WHERE api_usages.count < ?
      RETURNING count
    SQL
    !ApiUsage.connection.select_value(sql).nil?
  end

  private

  def today = @clock.call.in_time_zone(@time_zone).to_date
end
