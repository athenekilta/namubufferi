from django.db import connection
from django.http import JsonResponse

def get_debts():
    
    query = """
            SELECT
                uu.id AS user_id,
                uu.username,
                uu.first_name,
                uu.last_name,
                uu.alias,
                totals.total_paid
            FROM (
                SELECT
                    account_id,
                    SUM(price * quantity) AS total_paid
                FROM ledger_transaction
                WHERE state = 1
                GROUP BY account_id
                HAVING SUM(price * quantity) < 0
            ) totals
            INNER JOIN ledger_account la ON la.id = totals.account_id
            INNER JOIN users_user uu ON uu.id = la.user_id
            ORDER BY totals.total_paid ASC
            LIMIT 5;
            """

    with connection.cursor() as cursor:
        cursor.execute(query)
        rows = cursor.fetchall()

    # Convert query results into dictionary
    results = [dict(zip([column[0] for column in cursor.description], row)) for row in rows]

    return JsonResponse(results, safe=False)

def get_balances():
    query = """
            SELECT
                uu.id AS user_id,
                uu.username,
                uu.first_name,
                uu.last_name,
                uu.alias,
                totals.total_paid
            FROM (
                SELECT
                    account_id,
                    SUM(price * quantity) AS total_paid
                FROM ledger_transaction
                WHERE state = 1
                GROUP BY account_id
                HAVING SUM(price * quantity) > 0
            ) totals
            INNER JOIN ledger_account la ON la.id = totals.account_id
            INNER JOIN users_user uu ON uu.id = la.user_id
            ORDER BY totals.total_paid DESC
            LIMIT 5;
            """

    with connection.cursor() as cursor:
        cursor.execute(query)
        rows = cursor.fetchall()

    # Convert query results into dictionary
    results = [dict(zip([column[0] for column in cursor.description], row)) for row in rows]

    return JsonResponse(results, safe=False)