class Account
  class Current < ActiveSupport::CurrentAttributes
    attribute :account
  end

  def self.find(login)
    return unless login.to_s.match?(/\A[a-z0-9_-]{3,40}\z/)
    StudyStore.get("account/#{login}")
  end

  def self.create(login, password, owner: false)
    login = login.to_s.strip.downcase
    return unless login.match?(/\A[a-z0-9_-]{3,40}\z/) && password.to_s.bytesize.between?(12, 256)
    salt = SecureRandom.hex(16)
    account = { login:, salt:, digest: digest(password, salt), role: owner ? "admin" : "learner",
                owner:, blocked: false, revision: SecureRandom.uuid }
    guard = owner ? "WHERE NOT EXISTS (SELECT 1 FROM items WHERE id LIKE 'account/%')" : ""
    inserted = StudyStore.run(<<~SQL)
      INSERT OR IGNORE INTO items SELECT #{StudyStore.literal("account/#{login}")}, #{StudyStore.literal(account.to_json)}
      #{guard};
      SELECT changes();
    SQL
    account.stringify_keys if inserted.to_i == 1
  end

  def self.authenticate(login, password)
    account = find(login.to_s.strip.downcase)
    return unless account && !account["blocked"] && password.to_s.bytesize <= 256
    account if ActiveSupport::SecurityUtils.secure_compare(account["digest"], digest(password.to_s, account["salt"]))
  end

  def self.digest(password, salt)
    OpenSSL::KDF.scrypt(password, salt:, N: 2**17, r: 8, p: 1, length: 32).unpack1("H*")
  end
end
