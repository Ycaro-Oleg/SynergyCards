FactoryBot.define do
  factory :card_event do
    event_type { "MyString" }
    actor { "MyString" }
    payload { "" }
    from_column_id { 1 }
    to_column_id { 1 }
    card { nil }
  end
end
