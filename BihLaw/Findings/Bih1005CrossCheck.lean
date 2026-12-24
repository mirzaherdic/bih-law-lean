import BihLaw.Core
import BihLaw.Defeasible
import BihLaw.Defects
import BihLaw.Temporal

/-!
# BIH-1005, cross-check (MH-1201)

Second formalization, written without reading `BihLaw.Findings.Bih1005` or the finding's explanation
(`docs/method/cross-check.md`). Written from the claim in MH-1201, the text in
`corpus/canton-zenicko-dobojski/zakon-o-javnoj-ustanovi-univerzitet-u-zenici/` (the Commission's consolidated text
1/18 with 10/18, 13/21 and 12/26 applied; none of these three touches čl. 21b, 21e, 28 or 31) and the two issues of
Službene novine Zeničko-dobojskog kantona that wrote the provisions, read on zdk.ba: 6/05 (fileId 7036, a scan) and
6/09 (fileId 7171).

**The texts** (Zakon o Javnoj ustanovi Univerzitet u Zenici, Službene novine Zeničko-dobojskog kantona 1/18 –
prečišćeni tekst, 10/18, 13/21, 12/26):

* čl. 21b st. 1: "Stručno tijelo fakulteta, odnosno umjetničke akademije je naučno-nastavno, odnosno
  umjetničko-nastavno vijeće (u daljnjem tekstu: vijeće)."
* čl. 21b st. 5: "Rad vijeća biće uređen poslovnikom o radu kojeg donosi vijeće u roku od 30 dana od dana stupanja na
  snagu ovog zakona."
* čl. 21e st. 1: "Stručno tijelo naučnog instituta je naučno vijeće." St. 5: "Rad vijeća biće uređen poslovnikom o
  radu kojeg donosi vijeće u roku do 30 dana od stupanja na snagu ovog zakona."
* čl. 28: "Upravni odbor Univerziteta će donijeti Statut Univerziteta i uskladiti druge opće akte Univerziteta sa
  ovim zakonom u roku od šest mjeseci od dana njegovog stupanja na snagu."
* čl. 31: "Zakon stupa na snagu osmog dana od dana objavljivanja u „Službenim novinama Zeničko-dobojskog kantona“."
  (6/05 čl. 35, unchanged; renumbered by 6/09 čl. 16 and 21.)
* 6/05 (masthead "ZENICA, Petak 27. 05. 2005."), item 112: the original law, which has none of čl. 21a to 21i.
* 6/09 (masthead "ZENICA, ponedjeljak, 27.04.2009."), item 80: čl. 15 "Iza člana 21. dodaju se novi članovi „21.a“,
  „21.b“, … koji glase", čl. 20 "Član 30. mijenja se i glasi" (now čl. 28), čl. 24 "Ovaj Zakon stupa na snagu osmog dana
  od dana objavljivanja". Its own final articles (22 to 24) set no period for the councils' rules of procedure.

**Dates.** The act in force on 4 June 2005; the 30 days end on 4 July 2005 and the six months on 4 December 2005.
6/09 in force on 5 May 2009, the day the three duties, as worded, join the act.

**What complying means.** The body the article names adopts the act the article names on a day within the period. What
is possible: the article asks it only from 5 May 2009, so a body without that act on that day can adopt it only then
or later. A body that already has it counts as complying (left disjunct of `CompliantBy`), so the witness excludes it.

**Reading.** čl. 21b and 21e are articles *of the act*: 6/09 čl. 15 inserts them after its čl. 21. "Ovaj zakon" is
therefore the act, whose entry into force čl. 31 states. čl. 28 shows the same use: the general acts are aligned "sa
ovim zakonom", the whole act, within six months "od dana njegovog stupanja na snagu". Counted from 6/09's entry into
force every one of the periods can be met (`amending_law_reading_meetable`); the Assembly very likely meant that. The
finding rests on the text as written.

**What does not remove the defect.**
* The law on higher education published in the same issue (6/09, item 79), čl. 67 st. 5 and čl. 69 st. 8, gives the
  same two councils 30 days from *its own* entry into force (also 5 May 2009), and its successor (12/22, čl. 70 st. 7
  and čl. 72 st. 8) again. Those are separate duties of another act, which can be met; none of them says that it sets
  or moves the period of čl. 21b or 21e, so none is written as an exception.
* 6/05 čl. 30 already had the governing board adopt the University's 'Pravila' and the act on internal organisation
  within 90 days. The duty of čl. 28 as it now reads (the Statute, the alignment, six months) dates from 6/09.
-/

namespace BihLaw.Findings.Bih1005CrossCheck

open BihLaw

/-- 6/05, published 27 May 2005 (masthead). -/
def published6_05 : Date := ⟨2005, 5, 27⟩

/-- The act's entry into force (čl. 31, in 6/05 čl. 35): the eighth day after publication. -/
def inForce : Date := published6_05.addDays 8

theorem inForce_eq : inForce = ⟨2005, 6, 4⟩ := by decide

/-- čl. 21b st. 5 and 21e st. 5: 30 days from the act's entry into force. -/
def councilPeriodEnd : Date := inForce.addDays 30

theorem councilPeriodEnd_eq : councilPeriodEnd = ⟨2005, 7, 4⟩ := by decide +kernel

/-- čl. 28: six months from 4 June 2005. -/
def boardPeriodEnd : Date := ⟨2005, 12, 4⟩

/-- 6/09, published 27 April 2009 (masthead). -/
def published6_09 : Date := ⟨2009, 4, 27⟩

/-- 6/09's entry into force (its čl. 24): the day the duties join the act. -/
def dutyStart : Date := published6_09.addDays 8

theorem dutyStart_eq : dutyStart = ⟨2009, 5, 5⟩ := by decide

/-- The bodies the three articles address. -/
inductive Body where
  /-- čl. 21b st. 1: the 'naučno-nastavno, odnosno umjetničko-nastavno vijeće' of a faculty or an arts academy -/
  | teachingCouncil
  /-- čl. 21e st. 1: the 'naučno vijeće' of a scientific institute -/
  | scientificCouncil
  /-- čl. 28: 'Upravni odbor Univerziteta' -/
  | governingBoard
  | other
  deriving DecidableEq

/-- A body of the University on 5 May 2009. -/
structure Situation where
  body : Body
  /-- it already has what its article asks: the rules of procedure, or the Statute and the aligned general acts -/
  doneAtStart : Bool

structure Conduct where
  /-- the body adopts the act (or acts) its article asks -/
  adopts : Bool
  day : Date

def zdk (article : String) : Source :=
  { jurisdiction := .canton "Zeničko-dobojski", rank := .law
    act := "Zakon o Javnoj ustanovi Univerzitet u Zenici"
    gazette := "Službene novine Zeničko-dobojskog kantona 1/18 – prečišćeni tekst, 10/18, 13/21, 12/26"
    article }

/-- Complying, the period ending on `p`: already done, or done on a day the duty governs and within the period. -/
def CompliantBy (p : Date) (s : Situation) (c : Conduct) : Prop :=
  s.doneAtStart = true ∨ (c.adopts = true ∧ dutyStart ≤ c.day ∧ c.day ≤ p)

/-- The duty of article `a` on body `b`, the period ending on `p`. The one condition of each article is the body it
addresses; no exception is written. -/
def dutyBy (a : String) (b : Body) (p : Date) : Norm Situation Conduct :=
  { source := zdk a
    enacted := 20090505
    scope := fun s => s.body = b
    deontic := .duty (CompliantBy p) }

/-- čl. 21b st. 5 as written: "poslovnikom o radu kojeg donosi vijeće u roku od 30 dana od dana stupanja na snagu ovog
zakona". -/
def duty : Norm Situation Conduct := dutyBy "čl. 21b st. 5" .teachingCouncil councilPeriodEnd

/-- čl. 21e st. 5 as written: "u roku do 30 dana od stupanja na snagu ovog zakona". -/
def scientificDuty : Norm Situation Conduct := dutyBy "čl. 21e st. 5" .scientificCouncil councilPeriodEnd

/-- čl. 28 as written: "u roku od šest mjeseci od dana njegovog stupanja na snagu". -/
def boardDuty : Norm Situation Conduct := dutyBy "čl. 28" .governingBoard boardPeriodEnd

theorem impossibleAt_of_notDone {a : String} {b : Body} {p : Date} (hp : p < dutyStart) (s : Situation)
    (hb : s.body = b) (hn : s.doneAtStart = false) : ImpossibleDutyAt (dutyBy a b p) s := by
  refine ⟨⟨hb, fun _ h => by cases h⟩, ?_⟩
  intro c hc
  rcases hc with h | ⟨_, h1, h2⟩
  · rw [hn] at h; cases h
  · rw [Date.le_def] at h1 h2
    rw [Date.lt_def] at hp
    omega

theorem impossible_of_periodEnd {a : String} {b : Body} {p : Date} (hp : p < dutyStart) :
    ImpossibleDuty (dutyBy a b p) :=
  ⟨⟨b, false⟩, impossibleAt_of_notDone hp _ rfl rfl⟩

theorem councilPeriod_over : councilPeriodEnd < dutyStart := by
  rw [councilPeriodEnd_eq, dutyStart_eq]; decide

/-- čl. 21b st. 5 as written is an impossible duty. The witness: the teaching council of a faculty on 5 May 2009, when
the paragraph joined the act, without rules of procedure. It falls under the paragraph (it is the 'vijeće' of st. 1),
and its 30 days had ended on 4 July 2005. -/
theorem defect : ImpossibleDuty duty :=
  impossible_of_periodEnd councilPeriod_over

/-- The same for the institute's scientific council (čl. 21e st. 5). -/
theorem scientific_defect : ImpossibleDuty scientificDuty :=
  impossible_of_periodEnd councilPeriod_over

/-- The same for the governing board (čl. 28), whose six months had ended on 4 December 2005. -/
theorem board_defect : ImpossibleDuty boardDuty :=
  impossible_of_periodEnd (by rw [dutyStart_eq]; decide)

/-- The reading not taken: a period that ends on or after 6/09's entry into force can be met. -/
theorem meetable_of_periodEnd {a : String} {b : Body} {p : Date} (hp : dutyStart ≤ p) :
    ¬ ImpossibleDuty (dutyBy a b p) :=
  not_impossibleDuty_of_meetable (compliant := CompliantBy p) rfl
    fun _ _ => ⟨⟨true, dutyStart⟩, Or.inr ⟨rfl, Nat.le_refl _, hp⟩⟩

/-- Counted from 6/09's entry into force, the councils' 30 days (to 4 June 2009) can be met. -/
theorem amending_law_reading_meetable :
    ¬ ImpossibleDuty (dutyBy "čl. 21b st. 5" .teachingCouncil (dutyStart.addDays 30)) :=
  meetable_of_periodEnd (Date.le_addDays (by rw [dutyStart_eq]; decide) 30)

theorem amending_law_periodEnd_eq : dutyStart.addDays 30 = ⟨2009, 6, 4⟩ := by
  rw [dutyStart_eq]; decide +kernel

end BihLaw.Findings.Bih1005CrossCheck
