"""Register demo WebSocket channels on all tiers."""

from core.errors.app_error import AppError
from core.ws.contracts.register_channel_contract import ApplicationChannelSink
from modules.ws.demo_errors import DEMO_ROOM_NOT_IMPLEMENTED
from modules.ws.demo_ws_service import handle_demo_echo, handle_system


def register_demo_ws_channels(channels: ApplicationChannelSink) -> None:
    for register in (
        channels.public_channel,
        channels.authuser_channel,
        channels.service_channel,
    ):
        register("system", handle_system)
        register("demo/echo", handle_demo_echo)
        register("demo/room", _handle_demo_room_stub)


def _handle_demo_room_stub(ctx, msg):
    if msg.msg_type in ("subscribe", "unsubscribe"):
        raise AppError(DEMO_ROOM_NOT_IMPLEMENTED)
    return None
