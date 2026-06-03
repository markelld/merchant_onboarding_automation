require "test_helper"

class MerchantIntakeValidatorTest < ActiveSupport::TestCase
  VALID_ATTRS = {
    merchant_name: "Acme Supplements",
    website: "https://acmesupplements.com",
    contact_name: "Jordan Lee",
    contact_email: "jordan@acmesupplements.com",
    offer_name: "Spring CPA Offer",
    payout_type: "CPA",
    payout_amount: "45",
    tracking_method: "Postback"
  }.freeze

  test "returns no errors for valid input" do
    assert_empty MerchantIntakeValidator.call(VALID_ATTRS)
  end

  # Required field presence
  %i[merchant_name website contact_name contact_email offer_name payout_type payout_amount tracking_method].each do |field|
    test "flags missing #{field}" do
      errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(field => nil))
      assert_includes errors, "#{field} is missing"
    end
  end

  # contact_email regex: /\A[^@\s]+@[^@\s]+\z/
  test "accepts valid email" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(contact_email: "user@example.com"))
    assert_not_includes errors, "contact_email is invalid"
  end

  test "rejects email with no @" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(contact_email: "notanemail"))
    assert_includes errors, "contact_email is invalid"
  end

  test "rejects email with spaces" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(contact_email: "user @example.com"))
    assert_includes errors, "contact_email is invalid"
  end

  # website prefix check: must start with http:// or https://
  test "accepts http website" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(website: "http://example.com"))
    assert_not_includes errors, "website is invalid"
  end

  test "accepts https website" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(website: "https://example.com"))
    assert_not_includes errors, "website is invalid"
  end

  test "rejects website without protocol" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(website: "example.com"))
    assert_includes errors, "website is invalid"
  end

  # payout_amount regex: /\A\d+(\.\d+)?\z/
  test "accepts integer payout_amount" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(payout_amount: "45"))
    assert_not_includes errors, "payout_amount must be numeric"
  end

  test "accepts decimal payout_amount" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(payout_amount: "45.50"))
    assert_not_includes errors, "payout_amount must be numeric"
  end

  test "rejects negative payout_amount" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(payout_amount: "-10"))
    assert_includes errors, "payout_amount must be numeric"
  end

  test "rejects non-numeric payout_amount" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(payout_amount: "free"))
    assert_includes errors, "payout_amount must be numeric"
  end

  test "can return multiple errors at once" do
    errors = MerchantIntakeValidator.call(VALID_ATTRS.merge(contact_email: "bad", website: "bad", payout_amount: "bad"))
    assert_includes errors, "contact_email is invalid"
    assert_includes errors, "website is invalid"
    assert_includes errors, "payout_amount must be numeric"
  end
end
