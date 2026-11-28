"""Pytest plugin used by export_golden.py: while the engine's test suite runs, record every input the tests feed
to the engine (SMS, payee pairs, bill texts, categoriser calls, dedupe batches). Outputs are recomputed later by
the exporter, so this only collects inputs."""
import koin
import koin.accounts
import koin.categorize
import koin.dedupe
import koin.engine
import koin.payee

RECORD = {"sms": [], "payee": [], "categorize": [], "dedupe": [], "resolve": []}

_parse = koin.engine.parse


def _sms_tuple(sms):
    return {"body": sms.body, "sender": sms.sender, "ts": sms.timestamp_ms or 0}


def parse(sms):
    RECORD["sms"].append(_sms_tuple(sms))
    r = _parse(sms)
    if r.transaction is not None:
        r.transaction._golden_sms = _sms_tuple(sms)
    return r


koin.engine.parse = parse
koin.parse = parse

_display = koin.payee.display_payee


def display_payee(merchant, vpa):
    RECORD["payee"].append({"merchant": merchant, "vpa": vpa})
    return _display(merchant, vpa)


koin.payee.display_payee = display_payee

_categorize = koin.categorize.Categorizer.categorize


def categorize(self, t):
    RECORD["categorize"].append({
        "txn": t.to_dict(),
        "rules": [r.__dict__.copy() for r in self.rules],
        "learned": dict(self.learned),
    })
    return _categorize(self, t)


koin.categorize.Categorizer.categorize = categorize

_dedupe = koin.dedupe.dedupe


def dedupe(txns, own_names=None):
    sms = [getattr(t, "_golden_sms", None) for t in txns]
    if all(sms):
        RECORD["dedupe"].append({"sms": sms, "own_names": sorted(own_names or [])})
    return _dedupe(txns, own_names)


koin.dedupe.dedupe = dedupe

_resolve = koin.accounts.resolve_account_banks


def resolve_account_banks(txns):
    sms = [getattr(t, "_golden_sms", None) for t in txns]
    if all(sms):
        RECORD["resolve"].append({"sms": sms, "own_names": []})
    return _resolve(txns)


koin.accounts.resolve_account_banks = resolve_account_banks
