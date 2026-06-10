require "test_helper"

class UserTest < ActiveSupport::TestCase
  test "downcases and strips email_address" do
    user = User.new(email_address: " DOWNCASED@EXAMPLE.COM ")
    assert_equal("downcased@example.com", user.email_address)
  end

  test "requires an email_address" do
    user = User.new(username: "Newbie", password: "password")

    assert_not user.valid?
    assert user.errors[:email_address].any?
  end

  test "rejects a duplicate email_address in any letter casing" do
    user = User.new(username: "Imposter", email_address: users(:one).email_address.upcase, password: "password")

    assert_not user.valid?
    assert user.errors[:email_address].any?
  end

  test "requires a username" do
    user = User.new(email_address: "newbie@example.com", password: "password")

    assert_not user.valid?
    assert user.errors[:username].any?
  end

  test "rejects a duplicate username ignoring case" do
    user = User.new(username: users(:one).username.upcase, email_address: "newbie@example.com", password: "password")

    assert_not user.valid?
    assert user.errors[:username].any?
  end

  test "destroys the user's sessions with the user" do
    user = users(:one)
    user.sessions.create!

    assert_difference("Session.count", -1) { user.destroy }
  end

  test "keeps the domain associations for tackle box, catches, and likes" do
    user = users(:one)

    assert_respond_to user, :tackle_box_items
    assert_respond_to user, :fish_catches
    assert_respond_to user, :likes
  end

  test "filter_catches returns the user's catches newest first by default" do
    user = users(:one)
    bait = Bait.create!(name: "Test Spinner", category: "Spinner", image: "test.png")
    older = user.fish_catches.create!(bait: bait, species: "Walleye", weight: 2.5, length: 14.0, created_at: 2.days.ago)
    newer = user.fish_catches.create!(bait: bait, species: "Bluegill", weight: 1.5, length: 9.0, created_at: 1.hour.ago)

    assert_equal [newer, older], user.filter_catches.to_a
  end
end
