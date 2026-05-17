FactoryBot.define do
  factory :column do
    name { "MyString" }
    position { 1 }
    wip_limit { 1 }
    board { nil }
  end
end
