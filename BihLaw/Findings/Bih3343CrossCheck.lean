import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3343, cross-check (MH-2494)

Second formalization, written without reading `BihLaw.Findings.Bih3343` or the finding's explanation
(`docs/method/cross-check.md`).

* Izborni zakon Bosne i Hercegovine (Službeni glasnik BiH 23/01 … 24/24), čl. 7.1b st. 1: "Političke stranke,
  koalicije, liste nezavisnih kandidata i nezavisni kandidati imaju pravo: … b) organizirati i održavati javne skupove
  na kojima mogu slobodno iznositi svoje stavove kako bi stekli podršku birača; …"; st. 2: "Za javni skup iz tačke b)
  prethodnog stava nije potrebno odobrenje nadležnog organa, s tim što je organizator dužan dvadeset i četiri (24)
  sata prije održavanja takvog skupa o tome obavijestiti organ nadležan za održavanje javnog reda i mira."; st. 3: of two
  organisers for the same place and time, the one who gave notice in writing first has the right.
  čl. 1.1a tač. 7: the campaign starts 30 days before election day and ends where the 24 hours before the opening of the
  polling stations begin; čl. 7.1a: full freedom of election activities in the campaign "na teritoriji cijele Bosne i
  Hercegovine"; čl. 7.4 st. 1 tač. 1: no campaign rallies from 24 hours before the opening until the closing.
* Županija Posavska, Zakon o mirnom okupljanju (Narodne novine Županije Posavske 13/24), čl. 12 st. 1: "Organizator mirnog
  okupljanja dostavlja mjesno nadležnoj Policijskoj stanici obavijest o održavanju mirnog okupljanja … najkasnije pet dana
  prije održavanja mirnog okupljanja."; st. 3: at the latest 48 hours before, where the organiser "iz osobito opravdanih
  razloga" could not meet the term of st. 1; st. 4: "Policijska stanica je obaviještena o mirnom okupljanju kada joj je
  dostavljena potpuna i blagovremena obavijest."; čl. 13 st. 1: gatherings without a notice; čl. 30 st. 1 a): a fine for a
  legal person that "ne dostavi Policijskoj stanici obavijest sukladno članku 12. stavku (1)".

The norms collide: a party that notifies the police 24 hours before a rally on an open square may hold it under the election law
and is too late under the canton's.

**Readings.** The legal orders differ (a canton and the state), so neither *specialis* nor *posterior* orders the norms,
and neither law has a clause that gives way to the other: the conflict is genuine. St. 2 of čl. 7.1b is read as the whole of
what an organiser owes the authorities before the rally ("nije potrebno odobrenje …, s tim što …"), so a rally notified
24 hours before may be held. That is an inference: if st. 2 were only a duty of its own beside other laws, an earlier
notice would meet both (`no_collision_if_only_a_duty`). An organiser may always choose to do what both laws ask
(`both_can_be_met`): the conflict is of a permission with a duty, not of two duties.

Left out of the situation type, for both norms alike: a rally on a road (a permit under the traffic laws), the consent of the
owner of a private place, and a ban for danger to safety. The dates (`enacted`) are not given: across legal orders no rule uses them.

By st. 4 a late notice does not count as a notice at all.
-/

namespace BihLaw.Findings.Bih3343CrossCheck

open BihLaw

/-- Who organises the rally: the four of čl. 7.1b st. 1, or somebody else. -/
inductive Organiser where
  | party | coalition | independentList | independentCandidate | other
  deriving Repr, DecidableEq

/-- When the rally is held: in the campaign (čl. 1.1a tač. 7), in the silence of čl. 7.4 (24 hours before the polling
stations open until they close), or at another time. -/
inductive Period where
  | campaign | silence | other
  deriving Repr, DecidableEq

/-- Where it is held. -/
inductive Place where
  | openAir | closedSpace
  deriving Repr, DecidableEq

/-- A gathering planned in the canton.
* `publicRally`, `seeksVotes`: a "javni skup" at which the organiser states its views to win the voters' support (čl. 7.1b).
* `otherOrganiserFirst`: another organiser gave written notice first for the same place and time.
* `spontaneous`: a direct answer to an event in society.
* `unforeseen`: the police find 'osobito opravdani razlozi' (reasons the organiser could not foresee when organising). Whether they
  exist is a judgment, so the theorems leave the field open: they hold for both values.
* `intentionalTemporary`: a "namjerno i privremeno okupljanje". `inSightAndHearing`: the place is in sight and hearing of the
  "ciljani predmet okupljanja", which the organiser names in the notice by programme and aim (here the voters on the square).
  `voicesViews`: people gather to voice a common opinion and pass on common messages. -/
structure Rally where
  organiser : Organiser
  publicRally : Bool
  seeksVotes : Bool
  period : Period
  otherOrganiserFirst : Bool
  spontaneous : Bool
  unforeseen : Bool
  place : Place
  intentionalTemporary : Bool
  inSightAndHearing : Bool
  voicesViews : Bool
  deriving Repr, DecidableEq

/-- What the organiser does. `noticeHours`: hours between the police's receipt of the notice and the start of the rally (0: no
notice). `approved`: the police approved the rally by a decision. `held`: the rally is held. -/
structure Conduct where
  noticeHours : Nat
  approved : Bool
  held : Bool
  deriving Repr, DecidableEq

def electionSrc : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24",
    article := "čl. 7.1b st. 1 tač. b, st. 2" }

/-- Izborni zakon čl. 7.1b st. 1 b) with st. 2. Conditions: the organiser is one of the four named; the gathering is a "javni
skup" at which it states its views "kako bi stekli podršku birača"; it is held in the campaign (the narrow reading: st. 1
b) does not repeat it; it leaves out the silence of čl. 7.4). Exception: st. 3, another organiser gave notice first for
the same place and time. Allowed: to hold the rally with a notice 24 hours before, with or without an approval. -/
def electionPermit : Norm Rally Conduct :=
  { source := electionSrc,
    scope := fun r => r.organiser ≠ .other ∧ r.publicRally = true ∧ r.seeksVotes = true ∧ r.period = .campaign,
    exceptions :=
      [{ source := { electionSrc with article := "čl. 7.1b st. 3" }, holds := fun r => r.otherOrganiserFirst = true }],
    deontic := .permission fun _ c => c.held = true ∧ 24 ≤ c.noticeHours }

/-- The other reading, as a control: st. 2 only as a duty to give notice at least 24 hours before. -/
def electionDutyOnly : Norm Rally Conduct :=
  { electionPermit with deontic := .duty fun _ c => c.held = true → 24 ≤ c.noticeHours }

def cantonSrc : Source :=
  { jurisdiction := .canton "Posavski", rank := .law, act := "Zakon o mirnom okupljanju",
    gazette := "Narodne novine Županije Posavske 13/24", article := "čl. 12 st. 1" }

/-- Županija Posavska čl. 12 st. 1 with st. 3: "najkasnije pet dana prije održavanja mirnog okupljanja".
Conditions (čl. 2 st. 1 a) to c)): a "namjerno i privremeno okupljanje osoba" in the canton (the situation type), at a "javno
mjesto" ("prostor koji je u vidnom i slušnom kontaktu s ciljanim predmetom okupljanja"), "radi izražavanja zajedničkog
mišljenja i prenošenja zajedničkih poruka i stajališta".
Exceptions: čl. 13 st. 1 a) spontaneous gatherings; b) gatherings "registriranih/registrovanih političkih stranaka" held "u
zatvorenom prostoru" (a coalition is read as its parties). Item c), other purposes, needs a closed space too, so it is not written out.
Duty: whoever holds the gathering has given notice at least five days (120 hours) before; for the reasons of
čl. 12 st. 3 at least 48 hours before. -/
def cantonNotice : Norm Rally Conduct :=
  { source := cantonSrc,
    scope := fun r => r.intentionalTemporary = true ∧ r.inSightAndHearing = true ∧ r.voicesViews = true,
    exceptions :=
      [{ source := { cantonSrc with article := "čl. 13 st. 1 tač. a" }, holds := fun r => r.spontaneous = true },
       { source := { cantonSrc with article := "čl. 13 st. 1 tač. b" },
         holds := fun r => (r.organiser = .party ∨ r.organiser = .coalition) ∧ r.place = .closedSpace }],
    deontic := .duty fun r c => c.held = true → 48 ≤ c.noticeHours ∧ (r.unforeseen = false → 120 ≤ c.noticeHours) }

/-- A party holds an election rally on an open public square during the campaign; no other organiser asked for the place.
`u`: whether the police find reasons that could not be foreseen. -/
def witness (u : Bool) : Rally :=
  { organiser := .party, publicRally := true, seeksVotes := true, period := .campaign, otherOrganiserFirst := false,
    spontaneous := false, unforeseen := u, place := .openAir,
    intentionalTemporary := true, inSightAndHearing := true, voicesViews := true }

theorem permit_applies (u : Bool) : electionPermit.applies (witness u) := by
  refine ⟨⟨by simp [witness], rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [electionPermit] at he
  subst he
  simp [witness]

theorem notice_applies (u : Bool) : cantonNotice.applies (witness u) := by
  refine ⟨by simp [cantonNotice, witness], ?_⟩
  intro e he
  simp [cantonNotice] at he
  rcases he with rfl | rfl <;> simp [witness]

/-- Every notice given from 24 up to 48 hours before the rally is enough for the Izborni zakon and too late for the canton's law,
also with reasons that could not be foreseen. -/
theorem clash (u : Bool) (h : Nat) (h24 : 24 ≤ h) (h48 : h < 48) :
    ∃ c : Conduct, c.noticeHours = h ∧ (c.held = true ∧ 24 ≤ c.noticeHours) ∧
      ¬ (c.held = true → 48 ≤ c.noticeHours ∧ ((witness u).unforeseen = false → 120 ≤ c.noticeHours)) := by
  exact ⟨⟨h, false, true⟩, rfl, ⟨rfl, h24⟩, fun hd => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h48 (hd rfl).1)⟩

/-- **Witness**: the party notifies the police 24 hours before its rally on the square and holds it without an approval. The
Izborni zakon allows that; the canton's law asked for the notice five days before (48 hours in the exceptional case). It
collides whatever the police find about the reasons. -/
theorem collide (u : Bool) : Collide electionPermit cantonNotice (witness u) :=
  ⟨permit_applies u, notice_applies u,
    let ⟨c, _, hp, hd⟩ := clash u 24 (by decide) (by decide)
    ⟨c, hp, hd⟩⟩

theorem conflict : GenuineConflict electionPermit cantonNotice :=
  ⟨witness false, collide false, unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A notice five days before meets both laws: the organiser is not caught between two duties. -/
theorem both_can_be_met (r : Rally) :
    ∃ c : Conduct, c.held = true ∧ 24 ≤ c.noticeHours ∧
      (c.held = true → 48 ≤ c.noticeHours ∧ (r.unforeseen = false → 120 ≤ c.noticeHours)) :=
  ⟨⟨120, false, true⟩, rfl, by decide, fun _ => ⟨by decide, fun _ => by decide⟩⟩

/-- Control: with čl. 7.1b st. 2 read only as a duty of its own, nothing collides. -/
theorem no_collision_if_only_a_duty (r : Rally) : ¬ Collide electionDutyOnly cantonNotice r :=
  fun h => h.2.2 ⟨120, false, true⟩
    ⟨fun _ => by decide, fun _ => ⟨by decide, fun _ => by decide⟩⟩

/-- Control: a party's gathering in a closed space needs no notice under the canton's law, so nothing collides there. -/
theorem no_collision_in_closed_space (r : Rally) (hp : r.organiser = .party) (hc : r.place = .closedSpace) :
    ¬ Collide electionPermit cantonNotice r := by
  apply not_collide_of_defeated_right
  refine ⟨_, List.Mem.tail _ (List.Mem.head _), ?_⟩
  simp [hp, hc]

end BihLaw.Findings.Bih3343CrossCheck
