# Deadlock demo

Load the Week 4 schema and seed data, then open two separate MySQL sessions connected to the same server. The demo uses contract IDs `1` and `2`. Run each step in order. `SELECT ... FOR UPDATE` locks the selected row until the transaction ends. These statements do not change any values.

**1. Session A locks row 1.**

```sql
USE climb_risk;
START TRANSACTION;
SELECT contract_id FROM contracts WHERE contract_id = 1 FOR UPDATE;
```

**2. Session B locks row 2.**

```sql
USE climb_risk;
START TRANSACTION;
SELECT contract_id FROM contracts WHERE contract_id = 2 FOR UPDATE;
```

**3. Session A requests row 2.** It waits because B holds that lock. Leave A waiting and run step 4 in B before the lock wait times out.

```sql
SELECT contract_id FROM contracts WHERE contract_id = 2 FOR UPDATE;
```

**4. Session B requests row 1.** A holds that lock. Each session is now waiting for the other. InnoDB detects this cycle and rolls back one transaction, letting the other continue.

```sql
SELECT contract_id FROM contracts WHERE contract_id = 1 FOR UPDATE;
```

## Captured result

Its client printed this error:

```text
2026-12-04 05:20:23 [ERROR] Deadlock found when trying to get lock; try restarting transaction
```


## How to avoid it

we should lock shared rows in the same order, this would be the best practise, Here both sessions can lock contract 1 before contract 2, so one waits without creating a cycle.  
Keep transactions short and retry the entire transaction if MySQL still reports a deadlock.
