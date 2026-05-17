class WebhookVerifier
  DIGEST = OpenSSL::Digest::SHA256

  def initialize(secret)
    @secret = secret
  end

  def valid?(payload_body, signature_header)
    return false if signature_header.blank?

    expected = "sha256=#{OpenSSL::HMAC.hexdigest(DIGEST.new, @secret, payload_body)}"
    ActiveSupport::SecurityUtils.secure_compare(expected, signature_header)
  end
end
