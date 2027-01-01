module Twitch
  class CustomPowerUpsResource < Resource
    # Required scope: bits:read or channel:manage:power_ups
    # Accepts a user access token (broadcaster_id must match the authenticated user)
    # or an app access token with prior authorization from the broadcaster.
    def list(broadcaster_id:, ids: nil, only_manageable_rewards: nil)
      params = { broadcaster_id: broadcaster_id }
      params[:id] = ids if ids
      params[:only_manageable_rewards] = only_manageable_rewards unless only_manageable_rewards.nil?

      response = get_request("bits/custom_power_ups", params: params)
      collection(response, type: CustomPowerUp)
    end

    # Required scope: channel:manage:power_ups (user or app access token)
    # Available optional attributes: prompt, is_enabled, background_color,
    # is_user_input_required, is_max_per_stream_enabled, max_per_stream,
    # is_max_per_user_per_stream_enabled, max_per_user_per_stream,
    # is_global_cooldown_enabled, global_cooldown_seconds
    def create(broadcaster_id:, title:, bits:, **params)
      attributes = { title: title, bits: bits }.merge(params)
      path = query_path("bits/custom_power_ups", broadcaster_id: broadcaster_id)
      response = post_request(path, body: attributes)

      CustomPowerUp.new(response.body.dig("data")[0]) if response.success?
    end

    # Required scope: channel:manage:power_ups (user or app access token)
    # Only the app that created the Custom Power-up may update it.
    # Available attributes: is_paused, title, bits, prompt, is_enabled,
    # background_color, is_user_input_required, is_max_per_stream_enabled,
    # max_per_stream, is_max_per_user_per_stream_enabled,
    # max_per_user_per_stream, is_global_cooldown_enabled, global_cooldown_seconds
    def update(broadcaster_id:, id:, **params)
      path = query_path("bits/custom_power_ups", broadcaster_id: broadcaster_id, id: id)
      response = patch_request(path, body: params)

      CustomPowerUp.new(response.body.dig("data")[0]) if response.success?
    end

    # Required scope: channel:manage:power_ups (user or app access token)
    # Only the app that created the Custom Power-up may delete it.
    def delete(broadcaster_id:, id:)
      delete_request("bits/custom_power_ups", params: { broadcaster_id: broadcaster_id, id: id })
    end
  end
end
