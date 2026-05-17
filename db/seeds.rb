user = User.find_or_create_by!(email: "dev@synergycards.local") do |u|
  u.password = "password123"
end

board = user.boards.find_or_create_by!(name: "My Project") do |b|
  b.github_repo = "acme/my-app"
end

unless board.columns.any?
  backlog    = board.columns.create!(name: "Backlog",     position: 1)
  in_prog    = board.columns.create!(name: "In Progress", position: 2, wip_limit: 3)
  in_review  = board.columns.create!(name: "In Review",  position: 3)
  done       = board.columns.create!(name: "Done",        position: 4)

  card1 = backlog.cards.create!(title: "Set up CI pipeline", position: 1000.0)
  card1.card_events.create!(event_type: "created", actor: user.email, payload: {})

  card2 = in_prog.cards.create!(title: "Implement auth flow", position: 1000.0)
  card2.card_events.create!(event_type: "created", actor: user.email, payload: {})

  card3 = in_review.cards.create!(
    title: "Add PR #12 – login page",
    position: 1000.0,
    github_pr_number: 12,
    github_pr_url: "https://github.com/acme/my-app/pull/12",
    github_pr_state: "open"
  )
  card3.card_events.create!(event_type: "created", actor: user.email, payload: {})
  card3.card_events.create!(event_type: "pr_opened", actor: "github-bot", payload: { pr: { number: 12, title: "Add login page" } })

  board.column_mappings.create!(github_event: "pr_opened",           column: in_review)
  board.column_mappings.create!(github_event: "pr_merged",           column: done)
  board.column_mappings.create!(github_event: "pr_closed",           column: backlog)
  board.column_mappings.create!(github_event: "pr_review_requested", column: in_review)
end

puts "Seeded! Login: dev@synergycards.local / password123"
puts "Webhook URL: http://localhost:3000/webhooks/#{board.slug}"
puts "Webhook secret: #{board.webhook_secret}"
