# ActiveRecord-backed implementation of ConfigRepositoryPort.
# Maps between the Config AR model (table config, one row per account) and the
# Domain::AppConfig entity. An account's row is created with the column
# defaults the first time it's read.
class ConfigDatabaseAdapter
  include ConfigRepositoryPort

  def initialize(user_id:)
    @user_id = user_id
  end

  def current
    to_entity(record)
  end

  # Updates any subset of config fields and returns the updated entity.
  # Accepts delimiter:, compare_prompt:
  def update(**fields)
    row = record
    row.update!(fields)
    to_entity(row)
  end

  private

  MEMBERS = Domain::AppConfig.members.freeze

  # create_or_find_by! leans on the unique index on user_id, so two first
  # requests at once can't create two rows. If the insert instead collides on
  # the id (a table seeded with an explicit id leaves the id counter behind),
  # its follow-up lookup finds nothing and raises RecordNotFound, which the
  # controller shows as a 404. Each failed try moves the counter on, so trying
  # again gets a free id.
  def record
    Config.find_by(user_id: @user_id) || create_record
  end

  def create_record
    attempts = 0
    begin
      Config.create_or_find_by!(user_id: @user_id) { |row| row.compare_prompt = Domain::AppConfig::DEFAULT_COMPARE_PROMPT }
    rescue ActiveRecord::RecordNotFound
      attempts += 1
      retry if attempts < 3
      raise
    end
  end

  def to_entity(row)
    Domain::AppConfig.new(**row.attributes.symbolize_keys.slice(*MEMBERS))
  end
end
