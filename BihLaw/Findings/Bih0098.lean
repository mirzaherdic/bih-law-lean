import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-0098: appeal against an Agency act dismissing members of a bank's boards: eight days and no suspensive effect (Zakon o Agenciji FBiH čl. 12 st. 3–4) vs 15 days with suspensive effect (Odluka o superviziji čl. 21 st. 2, 3, 5)

Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine (Službene novine Federacije BiH 75/17, not
amended) and the Agency's Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne
i Hercegovine (Službene novine Federacije BiH 90/17, 94/21, 35/25, as in the corpus; neither amendment
touched čl. 19 or 21). Formalized in MH-122.

The law gives 15 days to appeal against the Agency's acts (čl. 12 st. 2) and, 'izuzetno', eight days
against its acts on withdrawing a licence, appointing an adviser, temporary/external administrator,
special administrator or liquidator, 'razrješenja članova uprave i nadzornog odbora', and applying a
restructuring tool (st. 3); an appeal against those acts does not suspend them (st. 4). The Agency's
decision on supervision copies the 15 days (čl. 21 st. 2) and the eight-day list (st. 3), but leaves out
the dismissal of board members, so against the Agency's rješenje withdrawing the members' consent and
demanding their dismissal (čl. 19 st. 5, ZoB čl. 166 st. 1) the bank has 15 days and its appeal suspends
the rješenje (st. 5).

Modelling choices.
* Situation: an appeal by a bank against a rješenje of the Agency issued in supervision (Odluka čl. 21
  st. 1, ZoA čl. 12 st. 1): the kind of act, and the day after delivery on which the appeal was lodged.
  Kinds: the withdrawal of consent with the demand for dismissal of board members (ZoB čl. 166 st. 1,
  Odluka čl. 19 st. 5); the acts on both eight-day lists (licence, adviser, administrators, liquidator,
  restructuring tool); any other act.
* Conduct: whether the second-instance commission (ZoA čl. 13, Odluka čl. 21 st. 2, 4) treats the appeal
  as lodged in time and decides it on the merits.
* The law's st. 3 is the norm formalized: the appeal against an act of its list may be lodged within
  eight days, so a later appeal is out of time. The decision's st. 2 is a permission to the bank (the
  appeal 'Banka može izjaviti … u roku od 15 dana'), and its st. 3 ('Izuzetno od stava (2)') an
  `Exception` for the acts of its own list, which omits dismissals.
* The second collision, suspensive effect (ZoA čl. 12 st. 4 against Odluka čl. 21 st. 5), has the same
  cause and is described in the finding, not formalized: one collision suffices for the conflict.
* Priority: the law outranks the decision (`superior`), which decides but does not reconcile; specialis
  and posterior do not reach across ranks. ZoB čl. 6 st. 2 ('Postupak po žalbi provodi se u skladu sa
  propisom kojim se reguliše rad Agencije i provedbenim propisima Agencije') sends appeals to both, and
  gives neither priority over the other: no `yields`. A bylaw against its law: genuine
  (`unsettled_of_rank_ne`).
-/

namespace BihLaw.Findings.Bih0098

/-- The kind of rješenje appealed against. -/
inductive ActKind where
  /-- Withdrawal of consent from members of the management or supervisory board and demand for their
  dismissal (ZoB čl. 166 st. 1; Odluka čl. 19 st. 5). -/
  | dismissal
  /-- An act on both eight-day lists: withdrawal of the licence, appointment of an adviser, external
  administrator, special administrator or liquidator, application of a restructuring tool. -/
  | listedInBoth
  /-- Any other act. -/
  | other
  deriving Repr, DecidableEq

/-- A bank's appeal against a rješenje of the Agency issued in supervision. -/
structure Appeal where
  kind : ActKind
  /-- The day after delivery of the rješenje on which the appeal was lodged. -/
  day : Nat
  deriving Repr

/-- Conduct: the second-instance commission treats the appeal as lodged in time. -/
abbrev Timely := Bool

def zoaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o Agenciji za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 75/17", article }

def odlukaSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Odluka o superviziji banaka i postupcima Agencije za bankarstvo Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 90/17, 94/21, 35/25", article }

/-- ZoA čl. 12 st. 3: "Izuzetno, protiv akta Agencije o oduzimanju dozvole, imenovanju savjetnika,
privremenog/eksternog upravnika, posebnog upravnika i likvidatora i razrješenja članova uprave i
nadzornog odbora, te primjene instrumenta restrukturiranja može se izjaviti žalba u roku osam dana od
dana dostavljanja akta stranci."

Conditions encoded: an act of the list (dismissal of board members, or an act on both lists).
Compliant: the appeal is treated as timely only if lodged within eight days of delivery. -/
def lawDeadline : Norm Appeal Timely :=
  { source := zoaSource "čl. 12 st. 3"
    scope := fun a => a.kind = .dismissal ∨ a.kind = .listedInBoth
    deontic := .duty fun a timely => timely = true → a.day ≤ 8 }

/-- Odluka o superviziji čl. 21 st. 3: "Izuzetno od stava (2) ovog člana, protiv rješenja Agencije o
oduzimanju dozvole, imenovanju savjetnika, eksternog upravnika, posebnog upravnika i likvidatora, te
primjene instrumenta restrukturiranja, Banka može izjaviti žalbu u roku od 8 dana od dana dostavljanja
rješenja." -/
def bylawEightDays : Exception Appeal :=
  { source := odlukaSource "čl. 21 st. 3", holds := fun a => a.kind = .listedInBoth }

/-- Odluka o superviziji čl. 21 st. 1: "Na osnovu činjenica utvrđenih u postupku i sačinjenog
zapisnika Agencija donosi rješenje o stvari koja je predmet postupka." St. 2: "Protiv rješenja iz stava
(1) ovog člana Banka može izjaviti žalbu Drugostepenoj komisiji Agencije u roku od 15 dana od dana
dostavljanja rješenja."

Conditions encoded: a rješenje of the Agency issued in supervision (the situation type), any kind; st. 3
as an exception. Allows: an appeal lodged within 15 days to be treated as timely. -/
def bylawDeadline : Norm Appeal Timely :=
  { source := odlukaSource "čl. 21 st. 2"
    scope := fun _ => True
    exceptions := [bylawEightDays]
    deontic := .permission fun a timely => timely = true ∧ a.day ≤ 15 }

/-- Witness: the Agency withdraws the consent of a bank's management board members and demands their
dismissal; the bank appeals on the twelfth day after delivery. -/
def witness : Appeal := { kind := .dismissal, day := 12 }

theorem collide : Collide bylawDeadline lawDeadline witness := by
  refine ⟨⟨trivial, ?_⟩, Norm.applies_of_no_exceptions rfl (Or.inl rfl), ?_⟩
  · intro e he
    simp only [bylawDeadline, List.mem_singleton] at he
    subst he
    simp [bylawEightDays, witness]
  · exact ⟨true, ⟨rfl, by decide⟩, fun h => absurd (h rfl) (by decide)⟩

/-- The witness in words: after an inspection the Agency, by rješenje under Odluka čl. 19 st. 5 and ZoB
čl. 166 st. 1, withdraws the consent of members of a bank's management board and demands their
dismissal. The bank appeals on day 12. Under the Odluka (čl. 21 st. 2; its eight-day list in st. 3 omits
dismissals) the appeal is in time; under the law (čl. 12 st. 3) it is eight days late. The commission
cannot both hear it and reject it as late. A bylaw against its law, neither yielding: the conflict is
genuine; the law prevails (`prevails`). -/
theorem conflict : GenuineConflict bylawDeadline lawDeadline :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Where they collide, the law is the one to apply (*lex superior*). -/
theorem prevails : Prevails lawDeadline bylawDeadline witness := by
  obtain ⟨hb, hl, _⟩ := collide
  refine ⟨hl, hb, ⟨.superior, Or.inl ⟨rfl, by decide⟩, fun h => h⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | express =>
    rcases hp with h | h
    · exact h
    · exact absurd h.2.2 (by unfold SameRank; decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact absurd h (by decide)
    · exact h

end BihLaw.Findings.Bih0098
