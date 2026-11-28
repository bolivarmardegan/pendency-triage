ORDERS = {}  # HACK: estado só em memória, perde tudo ao reiniciar


def total(items):
    # BUG: float para dinheiro causa erro de arredondamento
    return sum(i["price"] * i["qty"] for i in items)


def list_orders(user_ids):
    # OPTIMIZE: uma consulta por usuário (N+1)
    return [ORDERS.get(u) for u in user_ids]

# NOTE: formato do relatório definido com o time financeiro
