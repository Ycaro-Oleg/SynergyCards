module ApplicationHelper
  def pr_state_badge_class(state)
    case state
    when "open"   then "bg-green-900 text-green-300"
    when "merged" then "bg-purple-900 text-purple-300"
    when "closed" then "bg-red-900 text-red-300"
    else "bg-gray-800 text-gray-400"
    end
  end

  def event_dot_class(event_type)
    case event_type
    when "created"               then "bg-green-500"
    when "moved"                 then "bg-blue-500"
    when "pr_opened"             then "bg-green-400"
    when "pr_merged"             then "bg-purple-500"
    when "pr_closed"             then "bg-red-500"
    when "pr_review_requested"   then "bg-yellow-500"
    else "bg-gray-500"
    end
  end

  def event_description(event)
    case event.event_type
    when "created"
      "created this card"
    when "moved"
      from = event.from_column&.name || "unknown"
      to   = event.to_column&.name   || "unknown"
      "moved from #{from} to #{to}"
    when "pr_opened"   then "opened PR ##{event.payload.dig('pr', 'number')}"
    when "pr_merged"   then "merged PR ##{event.payload.dig('pr', 'number')}"
    when "pr_closed"   then "closed PR ##{event.payload.dig('pr', 'number')}"
    when "pr_review_requested" then "requested review on PR ##{event.payload.dig('pr', 'number')}"
    else event.event_type.humanize.downcase
    end
  end
end
