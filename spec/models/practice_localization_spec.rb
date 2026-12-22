require "rails_helper"

RSpec.describe PracticeCatalog, "localized cards" do
  it "keeps the same 36 tasks, code and score positions across languages" do
    english = I18n.with_locale(:en) { described_class.cards }
    russian = I18n.with_locale(:ru) { described_class.cards }
    expect(I18n.with_locale(:en) { described_class.cards.fetch("d-1").fetch(:title) }).to start_with("Databases")
    expect(russian.size).to eq(36)
    expect(russian.keys).to eq(english.keys)
    russian.each do |id, card|
      source = english.fetch(id)
      expect(card.keys).to eq(source.keys)
      expect(card[:patch]).to eq(source[:patch])
      expect(card[:marks].size).to eq(source[:marks].size)
      card.except(:patch).values.flatten.each { |text| expect(text).to match(/\p{Cyrillic}/) }
    end
  end
end
