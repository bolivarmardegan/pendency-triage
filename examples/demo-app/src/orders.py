ORDERS = {}  # HACK: in-memory state only, everything is lost on restart


def total(items):
    # BUG: using float for money causes rounding errors
    return sum(i["price"] * i["qty"] for i in items)


def list_orders(user_ids):
    # OPTIMIZE: one query per user (N+1)
    return [ORDERS.get(u) for u in user_ids]

# NOTE: report format agreed with the finance team
