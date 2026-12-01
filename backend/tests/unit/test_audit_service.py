"""Testes unitários para AuditService.sanitize_payload (BE-048).

Cobre:
- Mascaramento de campos sensíveis em nível raiz.
- Mascaramento recursivo em dicionários aninhados.
- Preservação de campos não sensíveis.
- Comportamento com ``None``, listas e tipos não-dict.
"""

import pytest

from app.services.audit_service import sanitize_payload, _MASK, _SENSITIVE_FIELDS


# ---------------------------------------------------------------------------
# Testes de sanitize_payload
# ---------------------------------------------------------------------------


class TestSanitizePayloadNone:
    """Sanitização de entrada None deve retornar None."""

    def test_returns_none_for_none_input(self) -> None:
        assert sanitize_payload(None) is None


class TestSanitizePayloadRootFields:
    """Mascaramento de campos sensíveis no nível raiz do dicionário."""

    def test_masks_password(self) -> None:
        payload = {"user_id": "abc", "password": "super-secret"}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["password"] == _MASK
        assert result["user_id"] == "abc"

    def test_masks_password_hash(self) -> None:
        payload = {"password_hash": "$2b$12$hash..."}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["password_hash"] == _MASK

    def test_masks_access_token(self) -> None:
        payload = {"access_token": "eyJhbGciOiJIUzI1NiJ9..."}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["access_token"] == _MASK

    def test_masks_refresh_token(self) -> None:
        payload = {"refresh_token": "eyJhbGciOiJIUzI1NiJ9..."}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["refresh_token"] == _MASK

    def test_masks_secret(self) -> None:
        payload = {"secret": "my-jwt-secret", "name": "app"}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["secret"] == _MASK
        assert result["name"] == "app"

    def test_masks_api_key(self) -> None:
        payload = {"api_key": "sk-prod-123"}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["api_key"] == _MASK

    def test_masks_all_sensitive_fields(self) -> None:
        """Todos os campos em _SENSITIVE_FIELDS devem ser mascarados."""
        payload = {field: f"valor-{field}" for field in _SENSITIVE_FIELDS}
        result = sanitize_payload(payload)
        assert result is not None
        for field in _SENSITIVE_FIELDS:
            assert result[field] == _MASK, f"Campo '{field}' não foi mascarado"

    def test_preserves_non_sensitive_fields(self) -> None:
        payload = {
            "user_id": "uuid-abc",
            "action": "enrollment.status_updated",
            "entity_id": "uuid-xyz",
            "status": "ACTIVE",
        }
        result = sanitize_payload(payload)
        assert result == payload


class TestSanitizePayloadNestedDicts:
    """Mascaramento recursivo em dicionários aninhados."""

    def test_masks_nested_password(self) -> None:
        payload = {
            "user": {
                "email": "user@test.com",
                "password": "nested-secret",
            }
        }
        result = sanitize_payload(payload)
        assert result is not None
        assert result["user"]["password"] == _MASK
        assert result["user"]["email"] == "user@test.com"

    def test_masks_deeply_nested(self) -> None:
        payload = {
            "level1": {
                "level2": {
                    "secret": "deep-secret",
                    "data": "keep-me",
                }
            }
        }
        result = sanitize_payload(payload)
        assert result is not None
        assert result["level1"]["level2"]["secret"] == _MASK
        assert result["level1"]["level2"]["data"] == "keep-me"

    def test_original_payload_not_mutated(self) -> None:
        """sanitize_payload deve retornar novo dict sem mutar o original."""
        original = {"password": "my-secret", "name": "test"}
        original_copy = dict(original)
        sanitize_payload(original)
        assert original == original_copy


class TestSanitizePayloadLists:
    """Comportamento com listas no payload."""

    def test_masks_dict_items_inside_list(self) -> None:
        payload = {
            "users": [
                {"name": "Alice", "password": "pw1"},
                {"name": "Bob", "password": "pw2"},
            ]
        }
        result = sanitize_payload(payload)
        assert result is not None
        assert result["users"][0]["password"] == _MASK
        assert result["users"][0]["name"] == "Alice"
        assert result["users"][1]["password"] == _MASK

    def test_preserves_non_dict_items_in_list(self) -> None:
        payload = {"ids": [1, 2, 3, "abc"]}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["ids"] == [1, 2, 3, "abc"]


class TestSanitizePayloadEdgeCases:
    """Casos de borda: tipos inesperados, dicts vazios."""

    def test_empty_dict(self) -> None:
        assert sanitize_payload({}) == {}

    def test_non_dict_value_passthrough(self) -> None:
        """Tipos não-dict são retornados sem modificação (robustez)."""
        result = sanitize_payload("not-a-dict")  # type: ignore[arg-type]
        assert result == "not-a-dict"

    def test_none_value_for_non_sensitive_key(self) -> None:
        payload = {"ip_address": None, "entity_id": "abc"}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["ip_address"] is None

    def test_key_case_insensitive_masking(self) -> None:
        """O mascaramento deve ser case-insensitive para o nome da chave."""
        payload = {"Password": "oops", "PASSWORD": "oops2"}
        result = sanitize_payload(payload)
        assert result is not None
        assert result["Password"] == _MASK
        assert result["PASSWORD"] == _MASK
