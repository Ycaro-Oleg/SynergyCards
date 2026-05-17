FactoryBot.define do
  factory :card do
    title { "MyString" }
    body { "MyText" }
    position { 1.5 }
    lock_version { 1 }
    github_pr_number { 1 }
    github_pr_url { "MyString" }
    github_pr_state { "MyString" }
    column { nil }
  end
end
