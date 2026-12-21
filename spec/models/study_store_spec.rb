require "rails_helper"

RSpec.describe StudyStore do
  it "uses a separate database during tests" do
    expect(Rails.env).to eq("test")
    expect(described_class.path).to eq(Rails.root.join("storage/test.sqlite3"))
  end

  it "refuses to delete a wrongly configured database even in test" do
    allow(described_class).to receive(:path).and_return(Rails.root.join("storage/development.sqlite3"))
    expect(FileUtils).not_to receive(:rm_f)
    expect { described_class.reset_test! }.to raise_error("Only the test database can be reset")
  end
end
