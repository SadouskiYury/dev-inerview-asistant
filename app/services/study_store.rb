require "open3"

# Existing unprefixed study data belongs only to the initial owner.

class StudyStore
  def self.path
    raise "Local study only" unless Rails.env.development? || Rails.env.test?
    Rails.root.join("storage", "#{Rails.env}.sqlite3")
  end

  def self.reset_test!
    unless Rails.env.test? && path == Rails.root.join("storage", "test.sqlite3")
      raise "Only the test database can be reset"
    end
    FileUtils.rm_f(path)
  end

  def self.run(sql)
    FileUtils.mkdir_p(path.dirname, mode: 0700)
    script = <<~SQL
      .timeout 5000
      CREATE TABLE IF NOT EXISTS items (id TEXT PRIMARY KEY, body TEXT NOT NULL);
      #{sql}
    SQL
    output, _, status = Open3.capture3("sqlite3", "-batch", "-bail", "-init", File::NULL,
                                       path.to_s, stdin_data: script)
    raise "SQLite operation failed" unless status.success?
    output
  end

  # Hex literals keep SQL and shell dot commands separate from arbitrary notes.
  def self.literal(value)
    "CAST(X'#{value.to_s.unpack1("H*")}' AS TEXT)"
  end

  def self.scoped(key)
    account = Account::Current.account
    return key if key.start_with?("account/") || !account || account["owner"]
    "profiles/#{account.fetch('login')}/#{key}"
  end

  def self.list(prefix)
    run("SELECT body FROM items WHERE instr(id, #{literal(scoped(prefix))}) = 1 ORDER BY rowid;")
      .lines.map { |line| JSON.parse(line) }
  end

  def self.get(id)
    data = run("SELECT body FROM items WHERE id = #{literal(scoped(id))};")
    JSON.parse(data) if data.present?
  end

  def self.put(id, data, condition: "1")
    run(<<~SQL)
      INSERT INTO items VALUES (#{literal(scoped(id))}, #{literal(JSON.generate(data))})
      ON CONFLICT(id) DO UPDATE SET body=excluded.body WHERE #{condition};
    SQL
  end

  def self.delete(id)
    run("DELETE FROM items WHERE id = #{literal(scoped(id))};")
  end
end
