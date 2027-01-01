require "test_helper"

class CustomPowerUpsResourceTest < WebmockTest
  def setup
    @client = Twitch::Client.new(client_id: "test_client_id", access_token: "test_token")
  end

  def test_custom_power_ups_list_returns_collection
    stub_helix(:get, "bits/custom_power_ups", query: { "broadcaster_id" => "123" },
      body: {
        data: [
          { id: "power-up-1", broadcaster_id: "123", title: "Confetti Cannon", bits: 100, is_enabled: true }
        ]
      }.to_json)

    power_ups = @client.custom_power_ups.list(broadcaster_id: "123")

    assert_instance_of Twitch::Collection, power_ups
    assert power_ups.data.all? { |power_up| power_up.is_a?(Twitch::CustomPowerUp) }
    assert_equal "power-up-1", power_ups.first.id
  end

  def test_custom_power_ups_list_supports_id_filter
    stub_request(:get, "#{HELIX_URL}/bits/custom_power_ups?broadcaster_id=123&id=power-up-1&id=power-up-2")
      .to_return(
        status: 200,
        body: {
          data: [
            { id: "power-up-1", broadcaster_id: "123", title: "Confetti Cannon", bits: 100, is_enabled: true },
            { id: "power-up-2", broadcaster_id: "123", title: "Spotlight", bits: 250, is_enabled: false }
          ]
        }.to_json,
        headers: { "Content-Type" => "application/json" }
      )

    power_ups = @client.custom_power_ups.list(broadcaster_id: "123", ids: [ "power-up-1", "power-up-2" ])

    assert_instance_of Twitch::Collection, power_ups
    assert_equal 2, power_ups.data.count
    assert_equal "Spotlight", power_ups.last.title
  end

  def test_custom_power_ups_list_supports_only_manageable_rewards
    stub_helix(:get, "bits/custom_power_ups",
      query: { "broadcaster_id" => "123", "only_manageable_rewards" => "true" },
      body: {
        data: [
          { id: "power-up-1", broadcaster_id: "123", title: "Alert the Horde", bits: 100, is_enabled: true }
        ]
      }.to_json)

    power_ups = @client.custom_power_ups.list(broadcaster_id: "123", only_manageable_rewards: true)

    assert_instance_of Twitch::Collection, power_ups
    assert_equal "Alert the Horde", power_ups.first.title
  end

  def test_custom_power_ups_create
    stub_helix(:post, "bits/custom_power_ups",
      query: { "broadcaster_id" => "123" },
      request_body: { title: "Alert the Horde", bits: 100, background_color: "#9147FF" },
      body: {
        data: [
          {
            id: "92af127c-7326-4483-a52b-b0da0be61c02",
            broadcaster_id: "123",
            title: "Alert the Horde",
            bits: 100,
            background_color: "#9147FF",
            is_enabled: true
          }
        ]
      }.to_json)

    power_up = @client.custom_power_ups.create(
      broadcaster_id: "123",
      title: "Alert the Horde",
      bits: 100,
      background_color: "#9147FF"
    )

    assert_instance_of Twitch::CustomPowerUp, power_up
    assert_equal "92af127c-7326-4483-a52b-b0da0be61c02", power_up.id
    assert_equal "Alert the Horde", power_up.title
    assert_equal 100, power_up.bits
  end

  def test_custom_power_ups_update
    stub_helix(:patch, "bits/custom_power_ups",
      query: { "broadcaster_id" => "123", "id" => "92af127c-7326-4483-a52b-b0da0be61c02" },
      request_body: { is_enabled: false, is_paused: true },
      body: {
        data: [
          {
            id: "92af127c-7326-4483-a52b-b0da0be61c02",
            broadcaster_id: "123",
            title: "Alert the Horde",
            bits: 100,
            is_enabled: false,
            is_paused: true
          }
        ]
      }.to_json)

    power_up = @client.custom_power_ups.update(
      broadcaster_id: "123",
      id: "92af127c-7326-4483-a52b-b0da0be61c02",
      is_enabled: false,
      is_paused: true
    )

    assert_instance_of Twitch::CustomPowerUp, power_up
    assert_equal false, power_up.is_enabled
    assert_equal true, power_up.is_paused
  end

  def test_custom_power_ups_delete
    stub_helix(:delete, "bits/custom_power_ups",
      query: { "broadcaster_id" => "123", "id" => "92af127c-7326-4483-a52b-b0da0be61c02" },
      status: 204, body: "")

    result = @client.custom_power_ups.delete(
      broadcaster_id: "123",
      id: "92af127c-7326-4483-a52b-b0da0be61c02"
    )

    assert_equal true, result
  end
end
