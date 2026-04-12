"""Callable contract for feature modules to attach routes to the three tier blueprints.

Core routes are registered in ``http_app`` via ``core.http.core_routes``.
Feature registrars are imported and invoked from ``modules.module_registry``.

Each registrar::

    def register_<feature>_routes(
        public: Blueprint,
        authuser: Blueprint,
        service: Blueprint,
    ) -> None: ...

**Path ownership (strict):** each feature owns a **namespace segment** under the
tier it uses — not ad-hoc verbs on the blueprint root. Good:

- ``/users/profile`` under ``authuser`` → full URL ``/authuser/users/profile``
- ``/billing/invoice`` under ``service`` → ``/service/billing/invoice``

Bad: ``/createUser`` or ``/doThing`` directly under ``/public`` with no feature
prefix — that blurs ownership and collides across teams.

**Future (optional):** pass a small facade (e.g. ``HttpContract`` with
``.public`` / ``.authuser`` / ``.service``) instead of raw blueprints so feature
code does not depend on Flask ``Blueprint`` types — similar to Dart ``HttpModule``.
"""
from __future__ import annotations

from collections.abc import Callable
from typing import TypeAlias

from flask import Blueprint

RouteRegistrar: TypeAlias = Callable[[Blueprint, Blueprint, Blueprint], None]
