import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0099, cross-check (MH-325)

Second formalization, written without reading `BihLaw.Findings.Bih0099` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-bankama/` (27/17, 22/25, 59/26; čl. 8, 24, 25 and 252 are as in 27/17) and
`corpus/fbih/odluka-o-uslovima-i-postupku-za-izdavanje-odbijanje-izdavanja-i-ukidanje-dozvole-za-rad-banke/`
(90/17, not amended).

**The provisions.** Zakon o bankama (Službene novine Federacije BiH 27/17, 22/25, 59/26):

* čl. 24 st. 2: "Minimalni iznos uplaćenog osnivačkog kapitala banke … ne može biti ispod
  15.000.000,00 KM".
* čl. 24 st. 3: "Dionice banke moraju biti u cijelosti uplaćene u novcu prije registracije banke,
  kao i prilikom svakog slјedećeg povećanja ukupne vrijednosti dionica."
* čl. 25 st. 1: "Dionice banke ne moraju biti uplaćene u novcu ako se ukupna vrijednost kapitala
  banke povećava: … c) ulogom u stvarima/nenovčanim ulogom za koji ulog je pribavljena prethodna
  saglasnost Agencije, …"; st. 4: "Sticanje dionica banke u nenovčanom ulogu propisat će Agencija."
  The exception covers increases of capital only, not the founding.
* čl. 14 st. 1: the bank becomes a legal person on entry in the court register.
* čl. 252: licence procedures begun before the law entered into force are finished under the old law.
* čl. 254: in force on the eighth day after publication (12. 4. 2017, so 20. 4. 2017).

Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke
(Službene novine Federacije BiH 90/17), a decision of the Agency's Upravni odbor adopted under ZoB
čl. 10, 13 and 248, in force 30. 11. 2017 (čl. 18):

* čl. 11 st. 2 tač. d: the founders' statements state that they will pay the founding contribution
  in cash within 7 days of the Agency's notice of a positive decision.
* čl. 11 st. 3: "Osnivači prilažu i notarski ovjerenu izjavu o ulogu u stvarima i pravima, koji će
  služiti neposredno i isključivo bankarskim poslovima … Izjava osnivača mora biti potpisana sa
  naznakom da će u roku od 15 dana od dana registracije banke kod nadležnog suda pokrenuti proceduru
  prijenosa vlasništva nad nekretninama na banku … Vrijednost kapitala uloženog u stvarima i pravima
  ne može iznositi više od 30% kapitala uloženog u novcu."
* čl. 11 st. 4: if the founder has not started the transfer in time, or the bank has not acquired
  ownership, he must pay the value in cash "u roku od 30 dana od dana upisa banke u registar".
* čl. 11 st. 5: the "osnivački ulog" made of securities is valued on the day the cash part is paid.

**The collision.** Founders apply for a licence after both acts entered into force. They pay
15.000.000 KM in cash and contribute a building worth 3.000.000 KM (20 % of the cash) for shares of
the founding capital, to be transferred within 15 days of registration, as čl. 11 st. 3 of the Odluka
allows. Under ZoB čl. 24 st. 3 the shares must be fully paid in cash before registration; shares
worth 3.000.000 KM are paid in kind, and after registration. The Odluka allows what the law forbids.

**Priority.** A bylaw against the law it implements: different ranks; neither text yields to the
other. Genuine (`unsettled_of_rank_ne`); the law prevails by *lex superior* (`law_prevails`).

**Readings.**

* The contribution in kind of čl. 11 st. 3 is read as a contribution for shares of the founding
  capital: the Odluka calls it "kapital uložen u stvarima i pravima" and, in st. 5, "osnivački ulog",
  and measures it against "kapital uložen u novcu"; st. 4 replaces it with cash, which only makes
  sense for a contribution owed for shares.
* ZoB čl. 8 tač. e, i and čl. 9 st. 2 tač. c (the founding contract and statute state "uloga u
  stvarima i pravima" and the "rok do kojeg su osnivači dužni da uplate ukupan iznos kapitala, kao i
  da prenesu nenovčani ulog") are lists of what the documents contain, in terms taken from company
  law; they do not lift the specific rule of čl. 24 st. 3 for banks. They show, though, that the law
  itself mentions founding contributions in kind, a tension inside the law that the Odluka may have
  meant to fill. Not modelled; it does not make the Odluka's permission lawful against čl. 24 st. 3.
* ZoB čl. 25 st. 4 ("Sticanje dionica banke u nenovčanom ulogu propisat će Agencija") is read within
  čl. 25, which is about increases of capital; it does not authorise in-kind founding contributions.
* The conditions on the assets (serving banking only, valued by an authorised person, unencumbered)
  are met in the witness; modelled as one field.
-/

namespace BihLaw.Findings.Bih0099CrossCheck

open BihLaw

/-- The founding of a bank in the Federation. -/
structure Situation where
  /-- founders apply to the Agency for a licence for a new bank (ZoB čl. 10 st. 1, Odluka čl. 3) -/
  founding : Bool
  /-- the licence procedure began before ZoB 27/17 entered into force (čl. 252) -/
  begunUnderOldLaw : Bool
  deriving Repr, DecidableEq

/-- How the founders pay for the founding shares (amounts in KM). -/
structure Conduct where
  /-- paid in cash before registration -/
  cashBeforeRegistration : Nat
  /-- contributed in things and rights, transferred to the bank after registration -/
  inKindAfterRegistration : Nat
  /-- the assets serve banking only, are valued by an authorised person and unencumbered
  (Odluka čl. 11 st. 3) -/
  assetsQualify : Bool
  deriving Repr, DecidableEq

def zobSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o bankama",
    gazette := "Službene novine Federacije BiH 27/17, 22/25, 59/26", article }

def odlukaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o uslovima i postupku za izdavanje, odbijanje izdavanja i ukidanje dozvole za rad banke",
    gazette := "Službene novine Federacije BiH 90/17", article }

/-- ZoB čl. 252. -/
def transitional : Exception Situation :=
  { source := zobSrc "čl. 252", holds := fun s => s.begunUnderOldLaw = true }

/-- ZoB čl. 24 st. 3: "Dionice banke moraju biti u cijelosti uplaćene u novcu prije registracije
banke". Condition: the founding of a bank. Duty: no part of the founding shares is paid other than
in cash before registration. Exception: čl. 252 (čl. 25 st. 1 concerns increases, not the founding). -/
def cashOnly : Norm Situation Conduct :=
  { source := zobSrc "čl. 24 st. 3",
    enacted := 20170420,
    scope := fun s => s.founding = true,
    exceptions := [transitional],
    deontic := .duty fun _ c => c.inKindAfterRegistration = 0 }

/-- Odluka čl. 11 st. 3: the founders may contribute things and rights serving banking, transferred
after registration, worth at most 30 % of the cash capital. Condition: the founding of a bank.
Permission: such a contribution beside the cash. -/
def inKind : Norm Situation Conduct :=
  { source := odlukaSrc "čl. 11 st. 3",
    enacted := 20171130,
    scope := fun s => s.founding = true,
    exceptions := [transitional],
    deontic := .permission fun _ c =>
      c.assetsQualify = true ∧ 10 * c.inKindAfterRegistration ≤ 3 * c.cashBeforeRegistration }

def witness : Situation := { founding := true, begunUnderOldLaw := false }

/-- 15.000.000 KM in cash and a building worth 3.000.000 KM transferred after registration. -/
def payment : Conduct :=
  { cashBeforeRegistration := 15000000, inKindAfterRegistration := 3000000, assetsQualify := true }

theorem collide : Collide inKind cashOnly witness := by
  refine ⟨⟨rfl, ?_⟩, ⟨rfl, ?_⟩, payment, ⟨rfl, by decide⟩, by decide⟩
  · intro e he
    simp [inKind] at he
    subst he
    simp [transitional, witness]
  · intro e he
    simp [cashOnly] at he
    subst he
    simp [transitional, witness]

theorem unsettled : ¬ Settled inKind cashOnly ∧ ¬ Settled cashOnly inKind :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- Founders of a new bank pay 15.000.000 KM in cash and contribute a building worth 3.000.000 KM for
founding shares, to be transferred after registration: the Odluka (čl. 11 st. 3) allows it, ZoB
čl. 24 st. 3 requires every share to be paid in cash before registration. A bylaw against its law:
genuine. -/
theorem conflict : GenuineConflict inKind cashOnly :=
  ⟨witness, collide, unsettled⟩

/-- The law is applied: it outranks the Odluka in one legal order. -/
theorem law_prevails : Prevails cashOnly inKind witness :=
  (superior_beats_posterior (a := cashOnly) (b := inKind) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

end BihLaw.Findings.Bih0099CrossCheck
