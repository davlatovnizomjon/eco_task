"""Trial runs of the local backend behind an HTTPS tunnel: debug pages off, the tunnel's `https` scheme trusted."""

from .base import *  # noqa: F403

DEBUG = False
SECURE_PROXY_SSL_HEADER = ("HTTP_X_FORWARDED_PROTO", "https")
