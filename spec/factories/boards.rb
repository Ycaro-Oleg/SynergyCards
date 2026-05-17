FactoryBot.define do
  factory :board do
    name { "MyString" }
    slug { "MyString" }
    github_repo { "MyString" }
    webhook_secret { "MyString" }
    user { nil }
  end
end
