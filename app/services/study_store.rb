require "open3"

# A single local profile. Keep the CLI boundary here until the sqlite3 gem is available.
class StudyStore
  def self.path
    raise "Local study only" unless Rails.env.development? || Rails.env.test?
    Rails.root.join("storage", "#{Rails.env}.sqlite3")
  end

  def self.reset_test!
    raise unless Rails.env.test?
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

  def self.list(prefix)
    run("SELECT body FROM items WHERE instr(id, #{literal(prefix)}) = 1 ORDER BY rowid;")
      .lines.map { |line| JSON.parse(line) }
  end

  def self.get(id)
    data = run("SELECT body FROM items WHERE id = #{literal(id)};")
    JSON.parse(data) if data.present?
  end

  def self.put(id, data, condition: "1")
    run(<<~SQL)
      INSERT INTO items VALUES (#{literal(id)}, #{literal(JSON.generate(data))})
      ON CONFLICT(id) DO UPDATE SET body=excluded.body WHERE #{condition};
    SQL
  end

  def self.delete(id)
    run("DELETE FROM items WHERE id = #{literal(id)};")
  end
end
