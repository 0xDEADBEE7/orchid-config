---
tags: [topo, navigation, http, react]
state: note
type: knowledge
---

# Trace behaviour from a button to an API

Does clicking `Buy` send the item ID to the API? Search for a value that
could cross the boundary. Use the smallest directory containing both sides
when the name is as common as `id`.

```console
$ rg -nHw 'id' tests/fixtures/frameworks/app | topo at | sort
tests/fixtures/frameworks/app/api/items/route.ts::GET (L1–4)
tests/fixtures/frameworks/app/items/[id]/page.tsx::Page (L3–6)
tests/fixtures/frameworks/app/items/buy.jsx::Buy (L5–7)
```

Check each handoff in the order a click would happen.

```console
$ topo 'tests/fixtures/frameworks/app/items/[id]/page.tsx::Page' | rg -F '<Buy'
  return <Buy id={id} />;
$ topo tests/fixtures/frameworks/app/items/buy.jsx::Buy
tests/fixtures/frameworks/app/items/buy.jsx::Buy (L5–7)
export const Buy = memo(function BuyButton({ id }) {
  return id ? <button onClick={() => alert(id)}>Buy</button> : null;
});
$ topo tests/fixtures/frameworks/app/api/items/route.ts::GET | rg -F 'searchParams'
  const id = new URL(request.url).searchParams.get('id');
```

The page passes `id` to `Buy`. The click calls `alert(id)`. The trace ends
there. The API separately reads a query parameter with the same name.

When a click does send a request, follow it one step at a time.

| From | Evidence to look for |
|---|---|
| Click handler | The call that sends the request, possibly inside a helper |
| Client | HTTP method, path and the field sent in the query or body |
| Router | Matching method and path after adding any route prefix |
| Handler | Where the field is read and which operation uses it |

Try `rg -nHF '/items' web/src api | topo at` with a distinctive path fragment
from the client. Check the raw hits too. Route registrations can live outside
functions, and a framework can build a route from filenames.

## Related

- [follow-a-relative-import](follow-a-relative-import.md)
- [find-uses-of-a-name](find-uses-of-a-name.md)
- [identify-behaviour-worth-testing](identify-behaviour-worth-testing.md)
- [SKILL](SKILL.md)
