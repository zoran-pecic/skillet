# Wiring clients and fakes — copy-paste reference

Taken from spisara (FastAPI + Nuxt), cut down to one domain (`users`) and one integration (`mailer`).
Rename the domain; keep the shape.

---

## Backend (FastAPI)

### 1. Public shapes — `app/modules/users/schemas.py`

```python
from uuid import UUID
from pydantic import BaseModel, EmailStr

class User(BaseModel):
    id: UUID
    email: EmailStr
    name: str
    active: bool

class UserCreate(BaseModel):
    email: EmailStr
    name: str
```

### 2. Client protocol + real + fake together — `app/modules/users/client.py`

Contract and implementations in one file, so extracting the module into a service touches only this file.

```python
from collections.abc import Iterable
from typing import Protocol
from uuid import UUID, uuid4

from app.core.db import Database
from app.modules.users.models import UserRow
from app.modules.users.schemas import User, UserCreate


class UserNotFound(Exception): ...
class EmailTaken(Exception): ...


class UsersClient(Protocol):
    async def get(self, user_id: UUID) -> User: ...          # raises UserNotFound
    async def list(self, *, active: bool | None = None) -> list[User]: ...
    async def create(self, data: UserCreate) -> User: ...     # raises EmailTaken
    async def deactivate(self, user_id: UUID) -> User: ...    # idempotent


class SqlUsersClient:
    def __init__(self, db: Database) -> None:
        self._db = db

    async def get(self, user_id: UUID) -> User:
        async with self._db.session() as s:
            row = await s.get(UserRow, user_id)
            if row is None:
                raise UserNotFound(user_id)
            return User.model_validate(row, from_attributes=True)
    # list / create / deactivate: same shape — each call is its own transaction


class InMemoryUsersClient:
    """Test/dev fake. Same behaviour as SqlUsersClient — proved by tests/contracts/test_users_client.py."""

    def __init__(self, users: Iterable[User] = ()) -> None:
        self._users = {u.id: u for u in users}

    async def get(self, user_id: UUID) -> User:
        try:
            return self._users[user_id]
        except KeyError:
            raise UserNotFound(user_id) from None

    async def list(self, *, active: bool | None = None) -> list[User]:
        return [u for u in self._users.values() if active is None or u.active == active]

    async def create(self, data: UserCreate) -> User:
        if any(u.email == data.email for u in self._users.values()):
            raise EmailTaken(data.email)
        user = User(id=uuid4(), email=data.email, name=data.name, active=True)
        self._users[user.id] = user
        return user

    async def deactivate(self, user_id: UUID) -> User:
        user = (await self.get(user_id)).model_copy(update={"active": False})
        self._users[user_id] = user
        return user
```

### 3. Integration client with a recording fake — `app/core/mailer.py`

```python
from dataclasses import dataclass, field
from typing import Protocol

@dataclass(frozen=True)
class Mail:
    to: str
    subject: str
    body: str

class Mailer(Protocol):
    async def send(self, mail: Mail) -> None: ...

class SmtpMailer:
    def __init__(self, host: str, port: int) -> None: ...
    async def send(self, mail: Mail) -> None: ...   # real SMTP

@dataclass
class CapturingMailer:
    """Fake: records every mail so tests assert on `.sent`."""
    sent: list[Mail] = field(default_factory=list)
    async def send(self, mail: Mail) -> None:
        self.sent.append(mail)
```

Same pattern for files (`LocalFilesClient` / `InMemoryFilesClient`), PDF (`WeasyPrintRenderer` / `FakePdfRenderer`),
rate limit (`InMemoryRateLimiter` / `NoRateLimiter`), clock (pass `now` in, or a `Clock` protocol).

### 4. All clients in one place — `app/clients.py`

```python
from dataclasses import dataclass
from app.core.db import Database, PostgresDatabase
from app.core.mailer import Mailer, SmtpMailer
from app.core.settings import Settings
from app.modules.users.client import SqlUsersClient, UsersClient

@dataclass(frozen=True)
class Clients:
    db: Database
    mailer: Mailer
    users: UsersClient

def sql_clients(settings: Settings, db: Database | None = None) -> Clients:
    db = db or PostgresDatabase.from_dsn(settings.database_dsn)
    return Clients(
        db=db,
        mailer=SmtpMailer(settings.smtp_host, settings.smtp_port),
        users=SqlUsersClient(db),        # later: HttpUsersClient(settings.users_url) — one line
    )
```

### 5. Composition root — `app/main.py`

```python
def create_app(settings: Settings, clients: Clients) -> FastAPI:
    """Build the app from explicit inputs; tests pass in-memory clients, prod passes sql_clients()."""
    @asynccontextmanager
    async def lifespan(_: FastAPI) -> AsyncIterator[None]:
        yield
        await clients.db.dispose()

    app = FastAPI(lifespan=lifespan)
    app.state.settings = settings
    app.state.clients = clients
    app.include_router(build_router())      # every route registered in one place
    return app

settings = load_settings()
app = create_app(settings, sql_clients(settings))
```

### 6. Dependencies — `app/deps.py`

```python
from typing import Annotated, cast
from fastapi import Depends, Request
from app.clients import Clients

def current_clients(request: Request) -> Clients:
    return cast(Clients, request.app.state.clients)

def current_users(c: Annotated[Clients, Depends(current_clients)]) -> UsersClient:
    return c.users

def current_mailer(c: Annotated[Clients, Depends(current_clients)]) -> Mailer:
    return c.mailer

Users = Annotated[UsersClient, Depends(current_users)]
MailerDep = Annotated[Mailer, Depends(current_mailer)]
```

### 7. Route: load → pure function → write — `app/modules/users/routes.py`

```python
async def invite_user(body: UserCreate, actor: OfficeAdmin, users: Users, mailer: MailerDep) -> User:
    user = await users.create(body)
    await mailer.send(invitation_mail(user, actor))   # invitation_mail is a pure function, tested alone
    return user
```

### 8. Test wiring — `tests/conftest.py`

```python
def memory_clients(**overrides: Any) -> Clients:
    base = Clients(db=FakeDatabase(), mailer=CapturingMailer(), users=InMemoryUsersClient())
    return dataclasses.replace(base, **overrides)

@dataclass
class Harness:
    app: FastAPI
    clients: Clients
    client: TestClient

_APPS: dict[int, FastAPI] = {}

def build_harness(clients: Clients | None = None, settings: Settings = TEST_SETTINGS) -> Harness:
    """The one place tests wire the app. Builds the app once per worker, swaps clients per test."""
    c = clients or memory_clients()
    app = _APPS.get(id(settings)) or _APPS.setdefault(id(settings), create_app(settings, c))
    app.state.clients = c
    return Harness(app, c, TestClient(app))

@pytest.fixture
def h() -> Harness:
    return build_harness()
```

A route test — no database, milliseconds:

```python
def test_invite_sends_one_mail() -> None:
    mailer = CapturingMailer()
    h = build_harness(memory_clients(mailer=mailer))
    r = h.client.post("/api/users", json={"email": "a@b.rs", "name": "Ana"}, cookies=admin_cookie(h))
    assert r.status_code == 201
    assert [m.to for m in mailer.sent] == ["a@b.rs"]
```

### 9. Contract tests keep the fake honest — `tests/contracts/`

```python
# tests/contracts/conftest.py
@pytest.fixture(params=["memory", pytest.param("sql", marks=pytest.mark.db)])
async def clients(request: pytest.FixtureRequest) -> AsyncIterator[Clients]:
    if request.param == "memory":
        yield memory_clients(); return
    db = PostgresDatabase.from_dsn(request.getfixturevalue("test_database_url"), pooled=False)
    yield sql_clients(TEST_SETTINGS, db=db)
    await truncate_all(db); await db.dispose()

# tests/contracts/test_users_client.py — every test runs against BOTH implementations
async def test_get_unknown_raises(clients: Clients) -> None:
    with pytest.raises(UserNotFound):
        await clients.users.get(uuid4())

async def test_deactivate_is_idempotent(clients: Clients) -> None:
    u = await clients.users.create(UserCreate(email="a@b.rs", name="Ana"))
    await clients.users.deactivate(u.id)
    assert (await clients.users.deactivate(u.id)).active is False
```

`pyproject.toml`: `addopts = "-n auto"` (pytest-xdist), marker `db`; the `test_database_url` fixture creates one migrated
database per worker (`<name>_gw0`, …) and skips when `TEST_DATABASE_URL` is unset. Fast loop: `uv run pytest -m "not db"`.

---

## Frontend (Nuxt 4 / Vue 3)

### 1. Types + client interface — `app/services/users/types.ts`

```ts
export interface User { id: string; email: string; name: string; active: boolean }
export interface UserCreate { email: string; name: string }
export class UserNotFound extends Error {}

export interface UsersClient {
  get(id: string): Promise<User>                  // rejects with UserNotFound
  list(q?: { active?: boolean }): Promise<User[]>
  create(data: UserCreate): Promise<User>
  deactivate(id: string): Promise<User>
}
```

### 2. HTTP implementation — `app/services/users/http.ts`

```ts
export function createHttpUsersClient(apiBase: string, fetchFn: typeof fetch = fetch): UsersClient {
  const req = createRequest(apiBase, fetchFn)   // ~/utils/http: JSON, errors → typed errors
  return {
    get: (id) => req<User>(`/api/users/${id}`),
    list: (q) => req<User[]>(`/api/users${q?.active === undefined ? '' : `?active=${q.active}`}`),
    create: (data) => req<User>('/api/users', { method: 'POST', body: data }),
    deactivate: (id) => req<User>(`/api/users/${id}/deactivate`, { method: 'POST' }),
  }
}
```

### 3. Memory implementation — `app/services/users/memory.ts`

```ts
export function createMemoryUsersClient(seed: User[] = [], opts: { latency?: number } = {}): UsersClient {
  const users = new Map(seed.map((u) => [u.id, u]))
  const wait = () => new Promise((r) => setTimeout(r, opts.latency ?? 0))
  return {
    async get(id) { await wait(); const u = users.get(id); if (!u) throw new UserNotFound(id); return u },
    async list(q) { await wait(); return [...users.values()].filter((u) => q?.active === undefined || u.active === q.active) },
    async create(data) { await wait(); const u = { id: crypto.randomUUID(), ...data, active: true }; users.set(u.id, u); return u },
    async deactivate(id) { const u = { ...(await this.get(id)), active: false }; users.set(id, u); return u },
  }
}
```

### 4. Services + injection key — `app/services/index.ts`, `app/services/create.ts`

```ts
// index.ts
export interface Services { users: UsersClient }
export const ServicesKey: InjectionKey<Services> = Symbol('services')

// create.ts
export const createMemoryServices = (opts: { latency?: number } = {}): Services => ({
  users: createMemoryUsersClient(demoUsers, { latency: opts.latency ?? 300 }),
})
export const createHttpServices = (apiBase: string, fetchFn: typeof fetch = fetch): Services => ({
  users: createHttpUsersClient(apiBase, fetchFn),
})
```

### 5. Composition root — `app/plugins/services.ts`

```ts
export default defineNuxtPlugin((nuxtApp) => {
  const { apiBase, dataSource } = useRuntimeConfig().public   // 'api' | 'memory'
  const services = dataSource === 'api' ? createHttpServices(apiBase) : createMemoryServices()
  nuxtApp.vueApp.provide(ServicesKey, services)
})
```

`nuxt.config.ts`: `runtimeConfig.public.dataSource: 'memory'` (local default) — Docker/prod sets
`NUXT_PUBLIC_DATA_SOURCE=api`. With `memory` the whole web runs without the API (demos, UI work).

### 6. The only way components get clients — `app/composables/useServices.ts`

```ts
export function useServices(): Services {
  const services = inject(ServicesKey, null)
  if (!services) throw new Error('services not provided (plugins/services.ts, or global.provide in tests)')
  return services
}
```

Components/composables: `const { users } = useServices()`. Never import `http.ts` / `memory.ts` directly.

### 7. Test helpers — `test/helpers/services.ts`

```ts
export const testServices = (): Services => createMemoryServices({ latency: 0 })

export function mountWith(component: Component, { services, props }: { services: Services; props?: Record<string, unknown> }) {
  return mount(component, { props, global: { provide: { [ServicesKey as symbol]: services } } })
}

// a component test — no API, milliseconds
it('lists active users', async () => {
  const services = testServices()
  await services.users.create({ email: 'a@b.rs', name: 'Ana' })
  const w = mountWith(UsersTable, { services })
  await flushPromises()
  expect(w.text()).toContain('Ana')
})
```

### 8. Web contract tests

One vitest suite per client, run against the memory client always and against the HTTP client when
`E2E_BASE_URL` points at a running API — the web twin of the API's `db` marker.

```ts
const targets = [['memory', () => createMemoryUsersClient()]] as const
// + ['http', () => createHttpUsersClient(process.env.E2E_BASE_URL!)] when E2E_BASE_URL is set
describe.each(targets)('UsersClient (%s)', (_, make) => {
  it('rejects unknown id', async () => { await expect(make().get('nope')).rejects.toBeInstanceOf(UserNotFound) })
})
```

### 9. Pure logic stays out of components

`app/utils/<domain>/*.ts`: plain values in, value out — no Vue, no fetch, no `window`, no `new Date()` (pass `now`),
no i18n (pass labels). Table-driven tests in `test/utils/`.
