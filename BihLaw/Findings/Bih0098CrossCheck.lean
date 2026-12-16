import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0098, cross-check (MH-325)

Second formalization, written without reading `BihLaw.Findings.Bih0098` or the finding's
explanation (docs/method.md, "Cross-check"). Written from the claim and the texts in
`corpus/fbih/zakon-o-agenciji-za-bankarstvo-federacije-bosne-i-hercegovine/` (75/17, no amending
act) and `corpus/fbih/odluka-o-superviziji-banaka-i-postupcima-agencije-za-bankarstvo-federacije-bosne-i-hercegovine/`
(90/17, 94/21, 35/25; neither amendment touches čl. 21).

**The provisions.** Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine
Federacije BiH 75/17), čl. 12:

* st. 1: "Na osnovu činjenica utvrđenih u postupku i sačinjenog zapisnika Agencija donosi akt o
  stvari koja je predmet postupka."
* st. 2: "Protiv akata iz stava (1) ovog člana može se izjaviti žalba u roku 15 dana od dana
  dostavljanja akta stranci."
* st. 3: "Izuzetno, protiv akta Agencije o oduzimanju dozvole, imenovanju savjetnika,
  privremenog/eksternog upravnika, posebnog upravnika i likvidatora i razrješenja članova uprave i
  nadzornog odbora, te primjene instrumenta restrukturiranja može se izjaviti žalba u roku osam dana
  od dana dostavljanja akta stranci."
* st. 4: "Žalba na akt Agencije ima odloženo dejstvo, osim u slučajevima iz stava (3) ovog člana kao
  i u svim drugim slučajevima gdje bi odlaganje izvršenja rješenja moglo imati posljedice na
  finansijsku stabilnost u kojim žalba ne odlaže izvršenje rješenja."
* čl. 52 (procedures begun before the law are finished under the old law), čl. 54 (in force
  12. 10. 2017).

Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine
(Službene novine Federacije BiH 90/17, 94/21, 35/25), a decision of the Agency's Upravni odbor under
čl. 5 st. 1 tač. h and čl. 19 st. 1 tač. c of the Agency law; it applies to the supervision of banks
seated in the Federation (čl. 1 st. 5):

* čl. 19 st. 5: the Agency "može rješenjem naložiti da se svim ili pojedinim članovima uprave i
  nadzornog odbora banke oduzme saglasnost za obavljanje funkcije i zahtijevati njihovo razrješenje
  … u skladu sa članu 166. Zakona."
* čl. 21 st. 1: "Na osnovu činjenica utvrđenih u postupku i sačinjenog zapisnika Agencija donosi
  rješenje o stvari koja je predmet postupka."
* čl. 21 st. 2: "Protiv rješenja iz stava (1) ovog člana Banka može izjaviti žalbu Drugostepenoj
  komisiji Agencije u roku od 15 dana od dana dostavljanja rješenja."
* čl. 21 st. 3: "Izuzetno od stava (2) ovog člana, protiv rješenja Agencije o oduzimanju dozvole,
  imenovanju savjetnika, eksternog upravnika, posebnog upravnika i likvidatora, te primjene
  instrumenta restrukturiranja, Banka može izjaviti žalbu u roku od 8 dana od dana dostavljanja
  rješenja." Dismissal of members of the management and supervisory board is not in the list.
* čl. 21 st. 5: "Žalba na rješenje Agencije ima odloženo dejstvo, izuzev u slučajevima iz stava (3)
  ovog člana, u kojim žalba ne odlaže izvršenje rješenja."
* čl. 25 st. 2: supervision procedures begun before the decision entered into force are finished
  under the decision 3/03; čl. 26: in force on the eighth day after publication (22. 11. 2017, so
  30. 11. 2017).

**The collision.** After a supervision procedure the Agency issues a decision under čl. 19 st. 5 of
the Odluka (ZoB čl. 166 st. 1) withdrawing the consent of members of a bank's management board and
requiring their dismissal, and serves it on the bank. The bank appeals on the twelfth day. Under the
Odluka (st. 2; the case is not in st. 3) it may appeal within 15 days, so the appeal is in time; under
the law (st. 3) the time limit is eight days, so the appeal is late (`conflict`). And the appeal, under
the Odluka st. 5, suspends execution, while under the law st. 4 it does not: the law allows the
Agency to execute the decision pending the appeal, the Odluka forbids it (`conflict_suspensive`).

**Priority.** A bylaw against the law it implements: different ranks; neither text yields to the
other. Genuine (`unsettled_of_rank_ne`); the law prevails by *lex superior* (`law_prevails`), so the
Odluka is unlawful where it collides.

**Readings.**

* "akt Agencije o … razrješenja članova uprave i nadzornog odbora" (law, st. 3) is read as covering
  the Agency's decision that withdraws consent and requires the dismissal (Odluka čl. 19 st. 5, ZoB
  čl. 166 st. 1): the Agency does not itself dismiss, so its act "o razrješenju" can only be that one.
* The time limits are modelled as permissions and duties of the appellant: the Odluka allows an
  appeal lodged within 15 days; the law makes an appeal against such an act lawful only within eight
  days. The suspensive effect is modelled as conduct of the Agency (executing pending appeal or not).
* The party is the bank (the Odluka names "Banka"; the law "stranka", which the bank is). Appeals by
  the dismissed persons are left out, for both norms alike.
* The law's further case in st. 4 (any case where postponement could affect financial stability)
  is not needed: dismissal is a case of st. 3 already.
-/

namespace BihLaw.Findings.Bih0098CrossCheck

open BihLaw

/-- The kind of act the Agency issues at the end of a supervision procedure. -/
inductive ActKind where
  /-- withdrawal of consent and requirement to dismiss members of the management or supervisory
  board (Odluka čl. 19 st. 5, ZoB čl. 166 st. 1) -/
  | dismissal
  /-- licence withdrawal, appointment of an adviser, external or special administrator or
  liquidator, or a resolution tool: the cases both lists share -/
  | sharedList
  /-- any other act on the matter of the procedure -/
  | other
  deriving Repr, DecidableEq

/-- A bank's appeal against an Agency act issued after supervision. -/
structure Situation where
  kind : ActKind
  /-- the act was issued on facts established in the procedure and the record (čl. 12 st. 1 /
  čl. 21 st. 1) -/
  afterProcedure : Bool
  /-- the act was served on the bank -/
  served : Bool
  /-- the bank is seated in the Federation and supervised by the Agency (Odluka čl. 1 st. 5) -/
  fbihBank : Bool
  /-- the procedure began before the law (čl. 52) -/
  begunBeforeLaw : Bool
  /-- the procedure began before the Odluka (čl. 25 st. 2) -/
  begunBeforeOdluka : Bool
  deriving Repr, DecidableEq

/-- What is done: the day after service on which the bank appeals (0 = no appeal), and whether the
Agency executes the act while the appeal is pending. -/
structure Conduct where
  appealDay : Nat
  executesPending : Bool
  deriving Repr, DecidableEq

def lawSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

def odlukaSrc (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 90/17, 94/21, 35/25", article }

def lawTransitional : Exception Situation :=
  { source := lawSrc "čl. 52", holds := fun s => s.begunBeforeLaw = true }

def odlukaTransitional : Exception Situation :=
  { source := odlukaSrc "čl. 25 st. 2", holds := fun s => s.begunBeforeOdluka = true }

/-- The cases of the law's čl. 12 st. 3. -/
def lawList (k : ActKind) : Bool := k == .dismissal || k == .sharedList

/-- The cases of the Odluka's čl. 21 st. 3. -/
def odlukaList (k : ActKind) : Bool := k == .sharedList

/-- Law čl. 12 st. 1–3. Conditions: an act after the procedure, served on the party, in a case of
st. 3. Duty: an appeal, if lodged, is lodged within eight days of service. -/
def lawDeadline : Norm Situation Conduct :=
  { source := lawSrc "čl. 12 st. 1, 3",
    enacted := 20171012,
    scope := fun s => s.afterProcedure = true ∧ s.served = true ∧ lawList s.kind = true,
    exceptions := [lawTransitional],
    deontic := .duty fun _ c => c.appealDay ≤ 8 }

/-- Odluka čl. 21 st. 1–3. Conditions: a decision after the procedure, served on a bank of the
Federation, not a case of st. 3. Permission: the bank may appeal within 15 days of service. -/
def odlukaDeadline : Norm Situation Conduct :=
  { source := odlukaSrc "čl. 21 st. 1, 2, 3",
    enacted := 20171130,
    scope := fun s => s.afterProcedure = true ∧ s.served = true ∧ s.fbihBank = true ∧
      odlukaList s.kind = false,
    exceptions := [odlukaTransitional],
    deontic := .permission fun _ c => 1 ≤ c.appealDay ∧ c.appealDay ≤ 15 }

/-- Law čl. 12 st. 4. Conditions: as st. 3. Permission: the appeal does not stay execution; the
Agency may execute the act pending the appeal. -/
def lawNoStay : Norm Situation Conduct :=
  { source := lawSrc "čl. 12 st. 3, 4",
    enacted := 20171012,
    scope := fun s => s.afterProcedure = true ∧ s.served = true ∧ lawList s.kind = true,
    exceptions := [lawTransitional],
    deontic := .permission fun _ c => 1 ≤ c.appealDay ∧ c.executesPending = true }

/-- Odluka čl. 21 st. 5. Conditions: as st. 2. Duty: once the bank appeals, the decision is not
executed while the appeal is pending ("ima odloženo dejstvo"). -/
def odlukaStay : Norm Situation Conduct :=
  { source := odlukaSrc "čl. 21 st. 3, 5",
    enacted := 20171130,
    scope := fun s => s.afterProcedure = true ∧ s.served = true ∧ s.fbihBank = true ∧
      odlukaList s.kind = false,
    exceptions := [odlukaTransitional],
    deontic := .duty fun _ c => 1 ≤ c.appealDay → c.executesPending = false }

/-- The witness: a decision requiring dismissal of management board members, served on a bank of the
Federation, after both acts entered into force. -/
def witness : Situation :=
  { kind := .dismissal, afterProcedure := true, served := true, fbihBank := true,
    begunBeforeLaw := false, begunBeforeOdluka := false }

theorem collide : Collide odlukaDeadline lawDeadline witness := by
  refine ⟨⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [odlukaDeadline] at he
    subst he
    simp [odlukaTransitional, witness]
  · intro e he
    simp [lawDeadline] at he
    subst he
    simp [lawTransitional, witness]
  · exact ⟨⟨12, false⟩, by decide, by decide⟩

theorem unsettled : ¬ Settled odlukaDeadline lawDeadline ∧ ¬ Settled lawDeadline odlukaDeadline :=
  unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)

/-- A bank served with the Agency's decision requiring the dismissal of members of its management
board appeals on the twelfth day. The Odluka (čl. 21 st. 2; dismissal is not in st. 3) allows an
appeal within 15 days; the law (čl. 12 st. 3) gives eight days. A bylaw against its law: genuine. -/
theorem conflict : GenuineConflict odlukaDeadline lawDeadline :=
  ⟨witness, collide, unsettled⟩

theorem collide_suspensive : Collide lawNoStay odlukaStay witness := by
  refine ⟨⟨⟨rfl, rfl, rfl⟩, ?_⟩, ⟨⟨rfl, rfl, rfl, rfl⟩, ?_⟩, ?_⟩
  · intro e he
    simp [lawNoStay] at he
    subst he
    simp [lawTransitional, witness]
  · intro e he
    simp [odlukaStay] at he
    subst he
    simp [odlukaTransitional, witness]
  · exact ⟨⟨5, true⟩, by decide, by decide⟩

/-- In the same case the bank appeals in time; the law lets the Agency execute the decision pending
the appeal (čl. 12 st. 4), the Odluka gives the appeal suspensive effect (čl. 21 st. 5). -/
theorem conflict_suspensive : GenuineConflict lawNoStay odlukaStay :=
  ⟨witness, collide_suspensive, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is applied: it outranks the Odluka in one legal order. -/
theorem law_prevails : Prevails lawDeadline odlukaDeadline witness :=
  (superior_beats_posterior (a := lawDeadline) (b := odlukaDeadline) rfl (by decide) (fun h => h) (fun h => h)
    collide.2.1 collide.1).2

/-- For the acts both lists share, the Odluka gives eight days too: the collision is the dismissal
case the Odluka leaves out. -/
theorem no_collision_on_shared (s : Situation) (h : s.kind = .sharedList) :
    ¬ Collide odlukaDeadline lawDeadline s := by
  intro hc
  have := hc.1.1.2.2.2
  simp [odlukaList, h] at this

end BihLaw.Findings.Bih0098CrossCheck
