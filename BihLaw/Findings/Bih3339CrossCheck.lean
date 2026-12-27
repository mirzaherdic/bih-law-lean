import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3339, cross-check (MH-2494)

Second formalization, written without reading `BihLaw.Findings.Bih3339` or the finding's explanation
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
* Hercegovačko-neretvanski kanton, Zakon o javnom okupljanju (Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08;
  no consolidated text, 13/08 applied in the corpus), čl. 2 st. 1: "Javna okupljanja građana u smislu ovog Zakona smatraju se
  okupljanja na otvorenom ili zatvorenom prostoru organizovana radi ostvarivanja … interesa građana te protesti, … i druga
  slična javna okupljanja organizovana u svrhu javnog izražavanja misli ili ostvarivanja političkih interesa građana.";
  čl. 3 st. 1: "Javno okupljanje mora se prijaviti, a prijava mora stići nadležnoj policijskoj upravi …, najkasnije 72 sata
  prije početka njegovog održavanja."; st. 2: seven kinds of gatherings that are not notified; čl. 5 st. 1: "Policijska
  uprava izdaje rješenje o odobrenju održavanja javnog okupljanja, nakon što utvrdi da su ispunjeni uslovi propisani ovim
  Zakonom."; čl. 17 st. 1 tač. 1: a fine for an organiser without a notice "kada je prijavljivanje javnog okupljanja obavezno".

The norms collide twice over: on the time of the notice (`clash_on_notice`) and on the approval (`clash_on_approval`, also with a
notice in time). That čl. 5 st. 1 makes the approval a condition for holding the rally is an inference: it tells the police
to decide, and no article says in so many words that a rally without the decision is forbidden (čl. 17 st. 1 tač. 2
punishes acting against the decision, čl. 11 st. 1 breaks up a gathering that was not notified). The conflict does not rest on it:
`conflict_on_notice_alone` uses only čl. 3 st. 1.

**Readings.** The legal orders differ (a canton and the state), so neither *specialis* nor *posterior* orders the norms,
and neither law has a clause that gives way to the other: the conflict is genuine. St. 2 of čl. 7.1b is read as the whole of
what an organiser owes the authorities before the rally ("nije potrebno odobrenje …, s tim što …"), so a rally notified
24 hours before may be held. That is an inference: if st. 2 were only a duty of its own beside other laws, an earlier
notice would meet both (`no_collision_if_only_a_duty`). An organiser may always choose to do what both laws ask
(`both_can_be_met`): the conflict is of a permission with a duty, not of two duties.

Left out of the situation type, for both norms alike: a rally on a road (a permit under the traffic laws), the consent of the
owner of a private place, and a ban for danger to safety. The dates (`enacted`) are not given: across legal orders no rule uses them.
-/

namespace BihLaw.Findings.Bih3339CrossCheck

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

/-- What sort of gathering it is, for čl. 3 st. 2. `folkFeast`, `funeral`: the usual ones of tač. 2 and 3; `usualMeeting`: usual meetings
and seminars not open to everybody (tač. 4); `unionMatters`: tač. 5; `cultureOrSport`: usual ones an organiser gives as its
regular work (tač. 6); `partyMeeting`: usual meetings and round tables of registered parties and associations (tač. 7). -/
inductive Sort' where
  | rally | religiousRite | folkFeast | funeral | usualMeeting | unionMatters | cultureOrSport | partyMeeting
  deriving Repr, DecidableEq

/-- A gathering planned in the canton.
* `publicRally`, `seeksVotes`: a "javni skup" at which the organiser states its views to win the voters' support (čl. 7.1b).
* `otherOrganiserFirst`: another organiser gave written notice first for the same place and time.
* `politicalOrViews`: organised to voice thoughts in public or to pursue citizens' political interests (čl. 2 st. 1).
* `otherInterests`: organised for the entertainment, cultural, religious or other interests of čl. 2 st. 1.
* `closedSpace`: in a closed space (čl. 2 st. 1 covers both, čl. 3 st. 2 tač. 4 to 7 only this one). -/
structure Rally where
  organiser : Organiser
  publicRally : Bool
  seeksVotes : Bool
  period : Period
  otherOrganiserFirst : Bool
  sort : Sort'
  politicalOrViews : Bool
  otherInterests : Bool
  closedSpace : Bool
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
  { jurisdiction := .canton "Hercegovačko-neretvanski", rank := .law, act := "Zakon o javnom okupljanju",
    gazette := "Službene novine Hercegovačko-neretvanskog kantona 4/00, 13/08",
    article := "čl. 3 st. 1, čl. 5 st. 1" }

/-- čl. 3 st. 2: the gatherings that are not notified. Tač. 1, 2 and 3 name no place (a rite outside religious premises only
at a believer's request); tač. 4 to 7 need a closed space or premises not open to the public. -/
def notNotified (r : Rally) : Prop :=
  r.sort = .religiousRite ∨ r.sort = .folkFeast ∨ r.sort = .funeral ∨
    ((r.sort = .usualMeeting ∨ r.sort = .unionMatters ∨ r.sort = .cultureOrSport ∨ r.sort = .partyMeeting) ∧
      r.closedSpace = true)

/-- čl. 2 st. 1, čl. 3 st. 1 and čl. 5 st. 1. Conditions: a gathering in the canton (the situation type), in the open or in a closed
space, organised for one of the interests of čl. 2 st. 1 or to voice thoughts or pursue political interests. Exception: čl. 3
st. 2. Duty: whoever holds it has given notice at least 72 hours before its start and has the approval of the police. -/
def cantonDuty : Norm Rally Conduct :=
  { source := cantonSrc,
    scope := fun r => r.politicalOrViews = true ∨ r.otherInterests = true,
    exceptions := [{ source := { cantonSrc with article := "čl. 3 st. 2" }, holds := notNotified }],
    deontic := .duty fun _ c => c.held = true → 72 ≤ c.noticeHours ∧ c.approved = true }

/-- čl. 3 st. 1 alone: only the time of the notice. -/
def cantonNotice : Norm Rally Conduct :=
  { cantonDuty with
    source := { cantonSrc with article := "čl. 3 st. 1" }
    deontic := .duty fun _ c => c.held = true → 72 ≤ c.noticeHours }

/-- A party holds an election rally on an open square during the campaign; no other organiser asked for the place. -/
def witness : Rally :=
  { organiser := .party, publicRally := true, seeksVotes := true, period := .campaign, otherOrganiserFirst := false,
    sort := .rally, politicalOrViews := true, otherInterests := false, closedSpace := false }

theorem permit_applies : electionPermit.applies witness := by
  refine ⟨⟨by simp [witness], rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp [electionPermit] at he
  subst he
  simp [witness]

theorem duty_applies : cantonDuty.applies witness := by
  refine ⟨Or.inl rfl, ?_⟩
  intro e he
  simp [cantonDuty] at he
  subst he
  simp [witness, notNotified]

/-- Every notice from 24 up to 72 hours before is enough for the Izborni zakon and too late for the canton's law, also with an
approval in hand. -/
theorem clash_on_notice (h : Nat) (h24 : 24 ≤ h) (h72 : h < 72) :
    ∃ c : Conduct, c.noticeHours = h ∧ c.approved = true ∧ (c.held = true ∧ 24 ≤ c.noticeHours) ∧
      ¬ (c.held = true → 72 ≤ c.noticeHours ∧ c.approved = true) :=
  ⟨⟨h, true, true⟩, rfl, rfl, ⟨rfl, h24⟩, fun hd => Nat.lt_irrefl _ (Nat.lt_of_lt_of_le h72 (hd rfl).1)⟩

/-- A rally notified in time for both laws but held without an approval: the Izborni zakon allows it, the canton's law does not. -/
theorem clash_on_approval (h : Nat) (h72 : 72 ≤ h) :
    ∃ c : Conduct, c.noticeHours = h ∧ (c.held = true ∧ 24 ≤ c.noticeHours) ∧
      ¬ (c.held = true → 72 ≤ c.noticeHours ∧ c.approved = true) :=
  ⟨⟨h, false, true⟩, rfl, ⟨rfl, Nat.le_trans (by decide) h72⟩, fun hd => by cases (hd rfl).2⟩

/-- **Witness**: the party notifies the police 24 hours before its rally on the square and holds it without an approval. The
Izborni zakon allows that; the canton's law asks for a notice 72 hours before and an approval. -/
theorem conflict : GenuineConflict electionPermit cantonDuty :=
  ⟨witness,
    ⟨permit_applies, duty_applies, ⟨24, false, true⟩, ⟨rfl, by decide⟩, fun hd => by cases (hd rfl).2⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The same without čl. 5 st. 1: the time of the notice alone is enough. -/
theorem conflict_on_notice_alone : GenuineConflict electionPermit cantonNotice :=
  ⟨witness,
    ⟨permit_applies, duty_applies, ⟨24, false, true⟩, ⟨rfl, by decide⟩,
      fun hd => absurd (hd rfl) (by decide)⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- A notice 72 hours before and an approval meet both laws: the organiser is not caught between two duties. -/
theorem both_can_be_met :
    ∃ c : Conduct, c.held = true ∧ 24 ≤ c.noticeHours ∧ (c.held = true → 72 ≤ c.noticeHours ∧ c.approved = true) :=
  ⟨⟨72, true, true⟩, rfl, by decide, fun _ => ⟨by decide, rfl⟩⟩

/-- Control: with čl. 7.1b st. 2 read only as a duty of its own, nothing collides. -/
theorem no_collision_if_only_a_duty (r : Rally) : ¬ Collide electionDutyOnly cantonDuty r :=
  fun h => h.2.2 ⟨72, true, true⟩ ⟨fun _ => by decide, fun _ => ⟨by decide, rfl⟩⟩

/-- Control: a usual party meeting in a closed space needs no notice, so nothing collides there. -/
theorem no_collision_at_closed_party_meeting (r : Rally) (hs : r.sort = .partyMeeting) (hc : r.closedSpace = true) :
    ¬ Collide electionPermit cantonDuty r := by
  apply not_collide_of_defeated_right
  refine ⟨_, List.Mem.head _, ?_⟩
  simp [notNotified, hs, hc]

end BihLaw.Findings.Bih3339CrossCheck
