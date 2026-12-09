from sqlalchemy import event, select
from sqlalchemy.engine import Engine
from sqlalchemy.orm import Session, selectinload

from db import make_engine
from models import Contract


def show_payouts(engine: Engine, *, eager: bool = False) -> int:
    select_count = 0

    with Session(engine) as session:
        # Attach after connecting so the driver's startup queries are not counted.
        @event.listens_for(session.connection(), "before_cursor_execute")
        def count_selects(_connection, _cursor, sql, _parameters, _context, _executemany):
            nonlocal select_count
            if sql.lstrip().upper().startswith("SELECT"):
                select_count += 1

        statement = select(Contract).order_by(Contract.contract_id)
        if eager:
            statement = statement.options(selectinload(Contract.payouts))

        for contract in session.scalars(statement):
            payouts = sorted(contract.payouts, key=lambda payout: payout.payout_id)
            details = ", ".join(f"{p.payout_date}: {p.amount:.2f}" for p in payouts)
            print(f"{contract.contract_code}: {details or 'no payouts'}")

    return select_count


def main() -> None:
    engine = make_engine(echo=True)
    try:
        print("Lazy loading")
        print(f"SELECT queries: {show_payouts(engine)}")
        print("\nWith selectinload")
        print(f"SELECT queries: {show_payouts(engine, eager=True)}")
    finally:
        engine.dispose()


if __name__ == "__main__":
    main()
