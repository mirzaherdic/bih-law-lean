import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0099: founding capital of a bank: shares paid in full in cash before registration (ZoB čl. 24 st. 3) vs contributions in kind, transferred after registration, of up to 30 % of the cash capital (Odluka o dozvoli za rad banke čl. 11 st. 3–4)

Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26; the corpus's rebuild, no official
consolidated text; čl. 8, 24 and 25 are as enacted in 27/17) and the Agency's Odluka o uslovima i
postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke (Službene novine Federacije BiH
90/17, not amended). Formalized in MH-122.

The law: 'Dionice banke moraju biti u cijelosti uplaćene u novcu prije registracije banke, kao i prilikom
svakog sljedećeg povećanja ukupne vrijednosti dionica' (čl. 24 st. 3). Its exceptions are written for
increases of capital only (čl. 25 st. 1: 'Dionice banke ne moraju biti uplaćene u novcu ako se ukupna
vrijednost kapitala banke povećava: … c) ulogom u stvarima/nenovčanim ulogom …'). The decision lets the
founders contribute things and rights serving the bank's business, valued by an authorised person and
unencumbered, up to 30 % of the capital paid in cash, and transfer them to the bank after registration:
the founder signs that 'u roku od 15 dana od dana registracije banke kod nadležnog suda' he will start
the transfer (čl. 11 st. 3), and only if he does not, or the bank does not acquire them, he pays their
value in cash within 30 days of the bank's registration (st. 4).

Modelling choices.
* Situation: the founding capital of a bank being licensed: the capital subscribed in cash and whether
  it is paid in full, the value of the contribution in things and rights, and the conditions čl. 11
  st. 3 sets for it (serves the bank's business directly and exclusively; valued by an authorised
  person in FBiH; real estate free of mortgage, securities free of pledge and not blocked).
* Conduct: whether the bank is registered with that founding capital, the contribution in kind not yet
  transferred to it.
* The decision states no permission in words; it follows from čl. 11 st. 3–4, which set the conditions
  of a contribution in kind and fix its transfer, or the payment of its value in cash, after
  registration. That is the permission formalized.
* The law's own references to contributions in kind at founding (čl. 8 tač. e: the founding contract
  states 'ukupan iznos osnivačkog (dioničkog) kapitala … sa opisom i procjenom vrijednosti uloga u
  stvarima i pravima'; tač. i: 'rok do kojeg su osnivači dužni … da prenesu nenovčani ulog') list what
  the contract must contain and can be filled with none; they do not lift čl. 24 st. 3. Čl. 25 st. 4
  ('Sticanje dionica banke u nenovčanom ulogu propisat će Agencija') stands in the article on capital
  increases, after the cases of st. 1. Neither is a clause by which čl. 24 st. 3 yields to the Agency's
  acts.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile. A bylaw
  against its law: genuine (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0099

/-- The founding capital of a bank being licensed. -/
structure Founding where
  /-- Capital subscribed in cash, KM. -/
  cash : Nat
  /-- The cash subscribed is paid in full. -/
  cashPaid : Bool
  /-- Value of the contribution in things and rights, KM. -/
  inKind : Nat
  /-- The things and rights serve the bank's business directly and exclusively (čl. 11 st. 3). -/
  servesBanking : Bool
  /-- Valued by an authorised person in FBiH; real estate free of mortgage, securities free of pledge
  and not blocked (čl. 11 st. 3). -/
  valuedUnencumbered : Bool
  deriving Repr

/-- Conduct: the bank is registered with this founding capital, the contribution in kind not yet
transferred. -/
abbrev Registered := Bool

def zobSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- ZoB čl. 24 st. 3: "Dionice banke moraju biti u cijelosti uplaćene u novcu prije registracije banke,
kao i prilikom svakog sljedećeg povećanja ukupne vrijednosti dionica."

Conditions encoded: the founding of a bank (the situation type). Compliant: the bank is registered only
if every share is paid in full in cash (no contribution in kind, the cash paid). -/
def cashBeforeRegistration : Norm Founding Registered :=
  { source := zobSource "čl. 24 st. 3"
    scope := fun _ => True
    deontic := .duty fun f registered => registered = true → f.inKind = 0 ∧ f.cashPaid = true }

/-- Odluka o dozvoli čl. 11 st. 3: "Osnivači prilažu i notarski ovjerenu izjavu o ulogu u stvarima i
pravima, koji će služiti neposredno i isključivo bankarskim poslovima, odnosno poslovnoj funkciji banke
(zgrada, poslovni prostor, računarska oprema i slična imovina). Ulog u stvarima i pravima izražava se u
novcu, pa osnivači uz ovu izjavu prilažu i akt o procjeni vrijednosti stvari i prava koju je izvršilo
ovlašteno lice u Federaciji BiH. Ako je u pitanju nekretnina, ona ne smije biti opterećena hipotekom …
Izjava osnivača mora biti potpisana sa naznakom da će u roku od 15 dana od dana registracije banke kod
nadležnog suda pokrenuti proceduru prijenosa vlasništva nad nekretninama na banku … Vrijednost kapitala
uloženog u stvarima i pravima ne može iznositi više od 30% kapitala uloženog u novcu." St. 4: "Ako
osnivač nije u propisanom roku iz stava (3) ovog člana pokrenuo procedure prijenosa vlasništva … osnivač
banke mora u roku od 30 dana od dana upisa banke u registar kod nadležnog suda uplatiti u novcu vrijednost
tih stvari i/ili prava."

Conditions encoded: a contribution in kind serving the bank's business, valued and unencumbered, of at
most 30 % of the cash capital; the cash paid (st. 2 tač. d). Allows: registration before the
contribution is transferred. -/
def inKindAfterRegistration : Norm Founding Registered :=
  { source := odlukaSource "čl. 11 st. 3–4"
    scope := fun f => 0 < f.inKind ∧ 10 * f.inKind ≤ 3 * f.cash ∧ f.servesBanking = true ∧
      f.valuedUnencumbered = true ∧ f.cashPaid = true
    deontic := .permission fun _ registered => registered = true }

/-- Witness: founders pay 15 000 000 KM in cash and contribute a building for the head office, valued
at 4 000 000 KM by an authorised valuer and free of mortgage. -/
def witness : Founding :=
  { cash := 15000000, cashPaid := true, inKind := 4000000, servesBanking := true,
    valuedUnencumbered := true }

theorem collide : Collide inKindAfterRegistration cashBeforeRegistration witness :=
  ⟨Norm.applies_of_no_exceptions rfl
      (show 0 < 4000000 ∧ 10 * 4000000 ≤ 3 * 15000000 ∧ true = true ∧ true = true ∧ true = true
        by decide),
    Norm.applies_of_no_exceptions rfl trivial,
    ⟨true, rfl, fun h => absurd (h rfl).1 (by decide)⟩⟩

/-- The witness in words: founders of a new FBiH bank pay 15 000 000 KM in cash and contribute a
building for its head office, valued at 4 000 000 KM (under 30 % of the cash) and free of mortgage. The
Agency's decision lets the bank be registered with that capital and the building be transferred after
registration (čl. 11 st. 3–4); the law requires every share to be paid in full in cash before
registration (čl. 24 st. 3), and its exceptions concern increases of capital only (čl. 25). A bylaw
against its law, neither yielding: the conflict is genuine. -/
theorem conflict : GenuineConflict inKindAfterRegistration cashBeforeRegistration :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

end BihLaw.Findings.Bih0099
