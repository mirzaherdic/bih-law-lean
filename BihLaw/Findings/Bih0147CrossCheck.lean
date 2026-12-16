import BihLaw.Definitions

/-!
# BIH-0147, cross-check (MH-379)

Second, independent formalization of BIH-0147 (`docs/method.md` "Cross-check", "Formalizing a definition
defect"), written from the claim in MH-379 and the articles of the Zakon o porezu na dodatu vrijednost
(Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25) in
`corpus/state/zakon-o-porezu-na-dodatu-vrijednost/articles.jsonl`, before the first module was opened.

**Claim.** 'Poreski obveznik' is defined for the whole act by čl. 12 (with čl. 44, which says who "nije
obveznik u smislu odredbi ovog zakona") and by čl. 71 st. 13, which adds that the taxpayer "predstavlja lice
koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona". Čl. 44 st. 1 measures the
small-business threshold on 'ukupan promet' (all turnover), čl. 57 st. 1 the registration threshold on
"oporezivi promet ... i promet dobrima oslobođenim uz kredit". Read as a condition, čl. 71 st. 13 then
contradicts čl. 12 with čl. 44 for a person whose turnover above 100.000 KM is all exempt without credit
(čl. 25): no meaning satisfies the definitions (`failure: unsatisfiable`).

## The set

One term (`Term.obveznik`: 'poreski obveznik' of čl. 12 st. 1 and čl. 71 st. 13 and 'obveznik' of čl. 12
st. 4–7 and čl. 44 are read as one term, as the act uses them interchangeably), three definitions:

* `def12`, čl. 12 st. 1 with st. 2–7: a person that independently carries on an economic activity (st. 1–3),
  or in whose name, or in whose own name for another's account, supplies are made (st. 4–5), unless it is a
  body of st. 6 supplying as a public authority and not in competition with private firms (st. 7). Where
  čl. 44 excludes the person, čl. 12 leaves the answer to čl. 44 (the special rule).
* `def44`, čl. 44 st. 1 with st. 2 and 3: a person whose total turnover does not exceed (and is not likely
  to exceed) the amount of čl. 57 st. 1 is not a taxpayer, unless it was registered before or its total
  turnover was above that amount (st. 2); a farmer whose household's cadastral income is below 15.000 KM is
  not one (st. 3).
* `def71 r s`, čl. 71 st. 13: "ima značenje dato članom 12." (čl. 12 read with čl. 44) and, on the reading
  `Art71.condition`, "predstavlja lice koje je obavezno da bude registrirano ... prema članu 57." as a
  further condition.

The registration duty under čl. 57 (`obliged57`) is read as widely as its words allow: st. 1 (taxable and
zero-rated turnover, with that of related firms, above 100.000 KM); st. 8 for **every** taxpayer that carries
on or starts taxable business (the deadline read as the duty, "oporezivo" read as not exempt: čl. 59 st. 1
and 2 set "oporezive" against "oslobođene" activities); st. 9 for every person whatever its status (the
subject "lica koja prvi put postaju ili mogu postati obveznici" read as no restriction), measured as the
reading `St9` says; st. 11 (farmers whose cadastral income exceeds the čl. 44 st. 3 amount); st. 12 (persons
disposing of goods deemed supplied by taxpayers).

Facts the set does not define are fields of `Person`. Amounts are in KM, each the larger of the previous
year's and the likely one ("prelazi ili je vjerovatno da će preći", "ne prelazi ili nije vjerovatno da će
preći").

## Readings and results

* `Art71`: `condition` (the claim's reading) or `description` (the words describe the čl. 12 taxpayer and have
  no force of their own).
* `St9`: what "promet dobara ili usluga u iznosu koji je veći od iznosa propisanog u stavu 1." in čl. 57 st. 9
  measures: `st1Measure`, the čl. 57 st. 1 turnover (taxable and zero-rated, with related firms), or
  `allTurnover`, all the person's turnover, exempt supplies included, as the same words "promet dobara ili
  usluga" measured against the same amount mean in čl. 44 st. 1 on the claim's reading.

Results:

* `defect`: on `condition` and `st1Measure`, unsatisfiable; the witness is the claim's company with
  200.000 KM of turnover, all exempt without credit (čl. 25 st. 1 tač. 4), never registered.
* `defect_allTurnover`: on `condition` and `allTurnover`, unsatisfiable too, on another witness: a company
  registered before (čl. 44 st. 2), now with 50.000 KM of turnover, all exempt. Čl. 44 st. 2 keeps it a
  taxpayer; no paragraph of čl. 57 obliges it to be registered. So the failure does not rest on the
  reading of čl. 57 st. 9; on `allTurnover` the claim's own witness is obliged under st. 9
  (`claimWitness_obliged_allTurnover`) and is no witness.
* `description_satisfiable`, `description_determined`: on `description` (either `St9`), the definitions
  have exactly one meaning, `base12 && !excluded44`.
-/

namespace BihLaw.Findings.Bih0147CrossCheck

open BihLaw.Definitions

def vat (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o porezu na dodatu vrijednost",
    gazette := "Službeni glasnik BiH 9/05, 35/05, 100/08, 33/17, 46/23, 80/23, 20/25", article }

/-- The one term: 'poreski obveznik' / 'obveznik'. -/
inductive Term where
  | obveznik
  deriving DecidableEq, Repr

/-- A person, by the facts the definitions use. -/
structure Person where
  /-- Čl. 12 st. 1–3: "samostalno obavlja privrednu djelatnost" (an activity of a producer, trader or
  service provider carried on for income, or the use of property or property rights for income); or
  st. 4–5: supplies or imports are made in its name and for its account, or by it in its own name for
  another's account. -/
  activity : Bool
  /-- Čl. 12 st. 6: a state, entity, District or local body, or a legal person founded by law to do the
  work of an administrative body, supplying "u okviru djelatnosti i transakcija u koje ulaze kao organi
  uprave". -/
  authority : Bool
  /-- Čl. 12 st. 7: such supplies "obavljaju se kao konkurencija firmama u privatnom vlasništvu". -/
  competes : Bool
  /-- Čl. 57 st. 1: "oporezivi promet dobrima ili uslugama i promet dobrima oslobođenim uz kredit" (KM). -/
  taxable : Nat
  /-- Turnover exempt without credit (čl. 24, čl. 25) (KM). -/
  exempt : Nat
  /-- Čl. 57 st. 1 second sentence: the turnover of related firms under common control that counts towards
  the threshold (KM). -/
  related : Nat
  /-- Čl. 44 st. 2: "obveznik koji je prethodno registriran, odnosno čiji je ukupan promet bio veći od
  iznosa određenog u članu 57. stav 1.". -/
  wasRegistered : Bool
  /-- Čl. 44 st. 3: "poljoprivrednik" (a household representative whose farming or forestry income tax is
  paid on cadastral income). -/
  farmer : Bool
  /-- The household's total cadastral income (čl. 44 st. 3, čl. 57 st. 11) (KM). -/
  cadastral : Nat
  /-- Čl. 57 st. 12: disposes of goods "koja se prema ovom zakonu tretiraju kao da su isporučena od strane
  obveznika koji obavljaju svoju poslovnu djelatnost". -/
  deemedGoods : Bool
  deriving DecidableEq, Repr

/-- Čl. 44 st. 1: "ukupan promet dobara ili usluga (u daljem tekstu: ukupan promet)", all the person's
turnover, exempt supplies included. -/
def total (x : Person) : Nat := x.taxable + x.exempt

/-- Čl. 12 st. 1–7. -/
def base12 (x : Person) : Bool := x.activity && !(x.authority && !x.competes)

/-- Čl. 44 st. 1–3: the persons that are "nije obveznik u smislu odredbi ovog zakona". -/
def excluded44 (x : Person) : Bool :=
  (decide (total x ≤ 100000) && !x.wasRegistered) || (x.farmer && decide (x.cadastral < 15000))

/-- The reading of čl. 71 st. 13's second limb. -/
inductive Art71 where
  | condition | description
  deriving DecidableEq, Repr

/-- What čl. 57 st. 9 measures against the čl. 57 st. 1 amount. -/
inductive St9 where
  | st1Measure | allTurnover
  deriving DecidableEq, Repr

/-- The turnover čl. 57 st. 9 compares with 100.000 KM. -/
def st9Turnover : St9 → Person → Nat
  | .st1Measure, x => x.taxable + x.related
  | .allTurnover, x => total x

/-- Obliged to be registered for VAT under čl. 57, read as widely as its words allow. -/
def obliged57 (s : St9) (m : Term → Person → Bool) (x : Person) : Bool :=
  -- st. 1: "Svako lice čiji oporezivi promet dobrima ili uslugama i promet dobrima oslobođenim uz kredit
  -- ... prelazi ili je vjerovatno da će preći prag od 100.000 KM dužno je da se registrira"
  decide (x.taxable + x.related > 100000)
  -- st. 8: "Obveznici podnose zahtjev za registraciju najkasnije osam dana prije započinjanja oporezivog
  -- poslovanja."
  || (m .obveznik x && decide (x.taxable > 0))
  -- st. 9: "Sva lica koja prvi put postaju ili mogu postati obveznici dužna su UIO podnijeti zahtjev za
  -- registraciju ... promet dobara ili usluga u iznosu koji je veći od iznosa propisanog u stavu 1."
  || decide (st9Turnover s x > 100000)
  -- st. 11: "UIO po službenoj dužnosti određuje PDV obavezu poljoprivrednika čiji katastarski prihod
  -- prelazi iznos predviđen stavom 3. člana 44."
  || (x.farmer && decide (x.cadastral > 15000))
  -- st. 12
  || x.deemedGoods

/-- Čl. 12 st. 1 (with st. 2–7), subject to čl. 44. -/
def def12 : Definition Term Person :=
  { term := .obveznik, source := vat "čl. 12 st. 1", scope := "",
    quote := "Poreski obveznik je svako lice koje samostalno obavlja privrednu djelatnost.",
    meaning := fun m x => if excluded44 x then m .obveznik x else base12 x }

/-- Čl. 44 st. 1 (with st. 2 and 3). -/
def def44 : Definition Term Person :=
  { term := .obveznik, source := vat "čl. 44 st. 1", scope := "u smislu odredbi ovog zakona",
    quote := "Lice čiji ukupan promet dobara ili usluga (u daljem tekstu: ukupan promet) u prethodnoj godini ne prelazi ili nije vjerovatno da će preći iznos određen članom 57. stav 1. ovog zakona nije obveznik u smislu odredbi ovog zakona.",
    meaning := fun m x => if excluded44 x then false else m .obveznik x }

/-- Čl. 71 st. 13, on the reading `r`, with čl. 57 st. 9 read as `s`. -/
def def71 (r : Art71) (s : St9) : Definition Term Person :=
  { term := .obveznik, source := vat "čl. 71 st. 13", scope := "U ovom zakonu",
    quote := "\"Poreski obveznik\" ima značenje dato članom 12. i predstavlja lice koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona.",
    meaning := fun m x =>
      base12 x && !excluded44 x &&
        (match r with
         | .condition => obliged57 s m x
         | .description => true) }

def readings (r : Art71) (s : St9) : List Reading :=
  [ { words := "i predstavlja lice koje je obavezno da bude registrirano u svrhe PDV-a prema članu 57. ovog zakona",
      source := vat "čl. 71 st. 13",
      taken := match r with
        | .condition => "a condition of the term: every taxpayer is obliged to register under čl. 57"
        | .description => "a description of the čl. 12 taxpayer, without force of its own",
      why := "the glossary entry joins the pointer to čl. 12 and the registration limb with 'i'; on the description reading the set is satisfiable and determined" },
    { words := "ima značenje dato članom 12.", source := vat "čl. 71 st. 13",
      taken := "čl. 12 read with čl. 44 (who 'nije obveznik u smislu odredbi ovog zakona')",
      why := "the reading most favourable to the act; čl. 12 alone would make the failure wider" },
    { words := "ukupan promet dobara ili usluga (u daljem tekstu: ukupan promet)", source := vat "čl. 44 st. 1",
      taken := "all the person's turnover, supplies exempt without credit included; only the amount is borrowed from čl. 57 st. 1",
      why := "'ukupan' (total), against čl. 57 st. 1's 'oporezivi promet ... i promet dobrima oslobođenim uz kredit'; čl. 33 st. 2 uses 'ukupnom prometu' for all turnover" },
    { words := "promet dobara ili usluga u iznosu koji je veći od iznosa propisanog u stavu 1. ovog člana",
      source := vat "čl. 57 st. 9",
      taken := match s with
        | .st1Measure => "the čl. 57 st. 1 turnover (taxable and zero-rated, with related firms): st. 9 sets the deadline of the st. 1 duty"
        | .allTurnover => "all the person's turnover, as the same words mean in čl. 44 st. 1",
      why := "the words borrow only the amount from st. 1, as čl. 44 st. 1 does; read as a procedural rule for st. 1, they take its measure. The failure holds on both (defect, defect_allTurnover)" },
    { words := "Obveznici podnose zahtjev za registraciju najkasnije osam dana prije započinjanja oporezivog poslovanja.",
      source := vat "čl. 57 st. 8",
      taken := "a registration duty of every taxpayer that carries on or starts taxable (not exempt) business",
      why := "the widest reading the words allow; čl. 59 st. 1 and 2 set 'oporezive' against 'oslobođene' activities, so exempt business is not 'oporezivo poslovanje'" },
    { words := "'Poreski obveznik' (čl. 12 st. 1, čl. 71 st. 13) and 'obveznik' (čl. 12 st. 4–7, čl. 44)",
      source := vat "čl. 12", taken := "one term",
      why := "čl. 12 under the heading 'Definicije' uses both for the same persons; čl. 44 st. 1 says 'nije obveznik u smislu odredbi ovog zakona'" } ]

/-- The definitions of 'poreski obveznik' for the whole act, on readings `r` and `s`. -/
def taxpayer (r : Art71) (s : St9) : DefinitionSet Term Person :=
  { defs := [def12, def44, def71 r s],
    defined := fun t => by cases t; exact ⟨def12, .head _, rfl⟩,
    readings := readings r s }

/-- Every satisfying meaning is `base12 && !excluded44`: čl. 12 and čl. 44 alone fix it. -/
theorem meaning_eq {r : Art71} {s : St9} {m : Term → Person → Bool} (hm : (taxpayer r s).Satisfied m)
    (x : Person) : m .obveznik x = (base12 x && !excluded44 x) := by
  have h12 := congrFun (hm def12 (.head _)) x
  have h44 := congrFun (hm def44 (.tail _ (.head _))) x
  simp only [def12, def44] at h12 h44
  cases he : excluded44 x
  · rw [he] at h12; simpa [he] using h12
  · rw [he] at h44; simpa [he] using h44

/-- The claim's witness: a company with 200.000 KM of turnover, all exempt without credit (financial
services, čl. 25 st. 1 tač. 4), no taxable or zero-rated turnover, no related firms, never registered. -/
def bank : Person :=
  { activity := true, authority := false, competes := false, taxable := 0, exempt := 200000, related := 0,
    wasRegistered := false, farmer := false, cadastral := 0, deemedGoods := false }

/-- A company registered before (čl. 44 st. 2) whose turnover is now 50.000 KM, all exempt without credit. -/
def formerlyRegistered : Person :=
  { activity := true, authority := false, competes := false, taxable := 0, exempt := 50000, related := 0,
    wasRegistered := true, farmer := false, cadastral := 0, deemedGoods := false }

/-- A satisfying meaning makes `w` a taxpayer under čl. 12 and čl. 44, and čl. 71 st. 13 (condition)
requires it to be obliged under čl. 57; if it is not, nothing satisfies the set. -/
theorem unsatisfiable_at {s : St9} (w : Person) (hb : (base12 w && !excluded44 w) = true)
    (hno : ∀ m : Term → Person → Bool, obliged57 s m w = (m .obveznik w && decide (w.taxable > 0)))
    (htax : w.taxable = 0) : DefinitionUnsatisfiable (taxpayer .condition s) := by
  apply unsatisfiable_of
  intro m hm
  have hw := meaning_eq hm w
  have h71 := congrFun (hm (def71 .condition s) (.tail _ (.tail _ (.head _)))) w
  simp only [def71] at h71
  rw [hno m, htax, hw, hb] at h71
  simp at h71

/-- **BIH-0147, cross-check.** On the claim's reading (čl. 71 st. 13 a condition, čl. 57 st. 9 measured as
st. 1), no meaning of 'poreski obveznik' satisfies čl. 12, čl. 44 and čl. 71 st. 13: the company `bank` is
a taxpayer under čl. 12 and čl. 44 and obliged to register under no paragraph of čl. 57. -/
theorem defect : DefinitionUnsatisfiable (taxpayer .condition .st1Measure) :=
  unsatisfiable_at bank (by decide) (fun m => by
    show (decide (0 + 0 > 100000) || _ || decide (0 + 0 > 100000) || (false && _) || false) = _
    simp) rfl

/-- On the other reading of čl. 57 st. 9 (all turnover) the set is unsatisfiable too: the company
`formerlyRegistered` stays a taxpayer by čl. 44 st. 2 and no paragraph of čl. 57 obliges it to be
registered. -/
theorem defect_allTurnover : DefinitionUnsatisfiable (taxpayer .condition .allTurnover) :=
  unsatisfiable_at formerlyRegistered (by decide)
    (fun m => by
      show (decide (0 + 0 > 100000) || _ || decide (0 + 50000 > 100000) || (false && _) || false) = _
      simp) rfl

/-- On `allTurnover` the claim's own witness is obliged to register under čl. 57 st. 9: that witness
depends on the reading of st. 9, the failure does not (`defect_allTurnover`). -/
theorem claimWitness_obliged_allTurnover (m : Term → Person → Bool) :
    obliged57 .allTurnover m bank = true := by
  show (_ || _ || decide (0 + 200000 > 100000) || _ || _) = true
  simp

/-- On the description reading (either `St9`) the definitions have a meaning: `base12 && !excluded44`. -/
theorem description_satisfiable (s : St9) : ¬ DefinitionUnsatisfiable (taxpayer .description s) :=
  not_unsatisfiable_of_satisfied (m := fun _ x => base12 x && !excluded44 x) (by
    intro d hd
    simp only [taxpayer, List.mem_cons, List.mem_singleton, List.not_mem_nil, or_false] at hd
    rcases hd with rfl | rfl | rfl <;> funext x <;>
      cases he : excluded44 x <;> simp [def12, def44, def71, he])

/-- On the description reading the meaning is fixed. -/
theorem description_determined (s : St9) : (taxpayer .description s).Determined :=
  determined_of fun _ _ h₁ h₂ t => by
    cases t
    funext x
    rw [meaning_eq h₁ x, meaning_eq h₂ x]

end BihLaw.Findings.Bih0147CrossCheck
