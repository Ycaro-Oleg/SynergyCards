class WebhooksController < ApplicationController
  skip_before_action :verify_authenticity_token
  before_action :find_board
  before_action :verify_signature

  def create
    delivery_id = request.headers["X-GitHub-Delivery"]
    event_name  = request.headers["X-GitHub-Event"]
    payload     = JSON.parse(request.raw_post)

    WebhookJob.perform_later(@board.id, event_name, payload, delivery_id)

    head :ok
  rescue JSON::ParserError
    head :bad_request
  end

  private

  def find_board
    @board = Board.find_by!(slug: params[:board_slug])
  rescue ActiveRecord::RecordNotFound
    head :not_found
  end

  def verify_signature
    verifier = WebhookVerifier.new(@board.webhook_secret)
    unless verifier.valid?(request.raw_post, request.headers["HTTP_X_HUB_SIGNATURE_256"] || request.headers["X-Hub-Signature-256"])
      head :unauthorized
    end
  end
end
