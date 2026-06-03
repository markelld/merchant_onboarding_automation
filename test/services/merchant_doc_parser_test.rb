require "test_helper"

class MerchantDocParserTest < ActiveSupport::TestCase
  VALID_TEXT = <<~TEXT
    Merchant Name: Acme Supplements
    Website: https://acmesupplements.com
    Contact Name: Jordan Lee
    Contact Email: jordan@acmesupplements.com
    Vertical: Health
    Country: US
    Currency: USD
    Offer Name: Spring CPA Offer
    Payout Type: CPA
    Payout Amount: 45
    Tracking Method: Postback
    Integration Notes: Need pixel and postback support
  TEXT

  test "parses all known fields" do
    result = MerchantDocParser.call(VALID_TEXT)
    assert_equal "Acme Supplements", result[:merchant_name]
    assert_equal "https://acmesupplements.com", result[:website]
    assert_equal "Jordan Lee", result[:contact_name]
    assert_equal "jordan@acmesupplements.com", result[:contact_email]
    assert_equal "Health", result[:vertical]
    assert_equal "US", result[:country]
    assert_equal "USD", result[:currency]
    assert_equal "Spring CPA Offer", result[:offer_name]
    assert_equal "CPA", result[:payout_type]
    assert_equal "45", result[:payout_amount]
    assert_equal "Postback", result[:tracking_method]
    assert_equal "Need pixel and postback support", result[:integration_notes]
  end

  test "ignores unknown fields" do
    result = MerchantDocParser.call("Unknown Field: something\nMerchant Name: Acme")
    assert_equal "Acme", result[:merchant_name]
    assert_nil result[:unknown_field]
  end

  test "handles empty input" do
    result = MerchantDocParser.call("")
    assert_empty result
  end

  test "handles lines without a colon" do
    result = MerchantDocParser.call("just some text\nMerchant Name: Acme")
    assert_equal "Acme", result[:merchant_name]
  end

  test "preserves values that contain colons" do
    result = MerchantDocParser.call("Integration Notes: Use postback: https://example.com")
    assert_equal "Use postback: https://example.com", result[:integration_notes]
  end
end
