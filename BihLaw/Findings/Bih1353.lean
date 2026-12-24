import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1353: time to apply to the public advertisement for a post of an employee (namještenik) in Kanton 10: eight days (K10 čl. 88 st. 1) vs not less than 15 (FBiH Zakon o namještenicima čl. 23 st. 4)

Formalized in MH-1014. "K10" is the Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji,
"ZN" the FBiH Zakon o namještenicima u organima državne službe.

K10:
* čl. 87: a post not filled by the internal advertisement is filled by a public one, published 'u dva dnevna lista koji se distribuiraju na
  cijelom teritoriju Bosne i Hercegovine i na web stranici tog tijela'.
* čl. 88 st. 1: 'Prijave na javni oglas dostavljaju se tijelu … u roku od osam (8) dana od dana objave u dnevnom tisku.' Čl. 93 st. 2 uses
  the same procedure for a fixed term.

ZN:
* čl. 23 st. 1: a post that cannot be filled by the internal advertisement is filled by a public one; st. 2: published in at least three
  daily newspapers distributed in the whole Federation.
* čl. 23 st. 4: 'Rok za javni oglas ne može biti kraći od 15 dana računajući od dana objavljivanja oglasa prema stavu 2. ovog člana.' Čl. 30
  st. 7: the same for a fixed term.

Does ZN bind the canton? Yes, by its own čl. 1, as long as the Constitutional Court of FBiH has not found ZN itself
unconstitutional (Ustav FBiH čl. IV.C.12 tač. b; a court that doubts a law refers it to that Court, čl. IV.C.11). U-27/09 (34/10)
found only 'kantona, grada i općine' in čl. 1 st. 1 of the Zakon o državnoj službi unconstitutional, and K10 čl. 115 (2014) finishes
the pending cases of employees under ZN, so ZN was applied there after that judgment. Its reasoning (the employment of officials is
social policy, a joint competence; the Parliament may not regulate it alone for other levels) would fit ZN; if the Court applied it to
ZN, this pair would fall.

Modelling choices.
* The situation is one advertised post with the days of its publication; the conduct is the last day for applications.
* 'U roku od osam (8) dana' fixes the period; it is no minimum. Čl. 88 st. 2 carries the public advertisement out 'na način propisan
  člankom 85. do članka 88.', and čl. 85 st. 4 keeps the internal one open 'najmanje osam (8) dana'; but st. 1 sets the period for the public one
  itself, without 'najmanje', so the general reference of st. 2 is not read as turning it into a minimum.
* The three dailies of ZN can contain the two of K10. The periods may start on different days, so the days are kept apart: published on one
  day, or less than seven days apart, the two cannot be met (`collide_of_less_than_seven`); a head who publishes again seven or more days
  after the three dailies, and counts from there, meets both (`no_collision_if_repeated_later`). Neither law asks for that.
* A K10 'namještenik' does supplementary work ('dopunski poslovi temeljne djelatnosti') that needs the professional exam (čl. 1 st. 4,
  79, 81); ZN covers supplementary and auxiliary work (čl. 6). `Work` keeps the two apart; the pair meets on the first.
* The claim is limited to the canton's own bodies (K10 čl. 1 st. 1). For local self-government and the other services K10 čl. 1 st. 2
  and čl. 112 apply the law only 'ako posebnim zakonom nije drukčije propisano', so there it may give way to ZN.
* K10 čl. 118 ends the application in the canton of 'drugi propisi koji su u suprotnosti s odredbama ovog Zakona'. It names no federal
  law, and a cantonal law cannot repeal one; it is not a clause by which ZN gives way.
* Priority: two legal orders, so *specialis* and *posterior* do not order the norms, and neither text gives way to the other
  (`unsettled_of_order_ne`).
-/

namespace BihLaw.Findings.Bih1353

open BihLaw

def k10Source (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law,
    act := "Zakon o državnim službenicima i namještenicima u tijelima državne službe u Hercegbosanskoj županiji",
    gazette := "Narodne novine Hercegbosanske županije 1/14, 5/16, 1/22, 10/22", article }

def znSource (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law,
    act := "Zakon o namještenicima u organima državne službe u Federaciji Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 49/05, 103/21", article }

/-- The work of a post. -/
inductive Work where
  /-- 'dopunski poslovi temeljne (osnovne) djelatnosti': K10 čl. 79 and ZN čl. 6 -/
  | supplementary
  /-- 'poslovi pomoćne djelatnosti': ZN čl. 6; under K10 čl. 81 not a namještenik's -/
  | auxiliary
  /-- any other work, such as a civil servant's -/
  | other
  deriving DecidableEq, Repr

/-- A post of an employee put to public advertisement. -/
structure Advertisement where
  /-- An administration body of the canton itself (K10 čl. 1 st. 1, ZN čl. 1). -/
  cantonalBody : Bool
  work : Work
  /-- The post is vacant and was not filled by the internal advertisement (K10 čl. 87, ZN čl. 23 st. 1). -/
  internalFailed : Bool
  /-- Day of the publication in at least three daily newspapers (ZN čl. 23 st. 2). -/
  threeDailiesDay : Nat
  /-- Day of the publication in the daily press from which K10 čl. 88 st. 1 counts. -/
  pressDay : Nat
  deriving DecidableEq, Repr

/-- K10 čl. 88 st. 1 with čl. 87 (quoted above).

Conditions encoded: a body of the canton; a post of an employee not filled internally. Compliant: the last day for applications is the
eighth day after the publication in the daily press. -/
def cantonal : Norm Advertisement Nat :=
  { source := k10Source "čl. 88 st. 1"
    enacted := 20140121
    scope := fun a => a.cantonalBody = true ∧ a.work = .supplementary ∧ a.internalFailed = true
    deontic := .duty fun a closing => closing = a.pressDay + 8 }

/-- ZN čl. 23 st. 4 with st. 1, 2, čl. 1 and 6 (quoted above).

Conditions encoded: a body of the canton; a post of an employee not filled internally. Compliant: at least 15 days from the publication
in the three dailies to the last day for applications. -/
def federal : Norm Advertisement Nat :=
  { source := znSource "čl. 23 st. 4"
    enacted := 20050816
    scope := fun a => a.cantonalBody = true ∧ (a.work = .supplementary ∨ a.work = .auxiliary) ∧ a.internalFailed = true
    deontic := .duty fun a closing => a.threeDailiesDay + 15 ≤ closing }

/-- Every advertisement both laws govern collides when the cantonal period starts less than seven days after the three dailies. -/
theorem collide_of_less_than_seven (a : Advertisement) (h : cantonal.scope a) (hd : a.pressDay < a.threeDailiesDay + 7) :
    Collide cantonal federal a := by
  refine ⟨Norm.applies_of_no_exceptions rfl h, Norm.applies_of_no_exceptions rfl ⟨h.1, Or.inl h.2.1, h.2.2⟩, ?_⟩
  intro closing ⟨hc, hf⟩
  have hc' : closing = a.pressDay + 8 := hc
  have hf' : a.threeDailiesDay + 15 ≤ closing := hf
  omega

/-- Witness: a cantonal ministry could not fill a post internally and advertises it in three dailies on one day. -/
def witness : Advertisement :=
  { cantonalBody := true, work := .supplementary, internalFailed := true, threeDailiesDay := 0, pressDay := 0 }

/-- In the witness the cantonal law closes the applications on day 8, ZN not before day 15. A person who applies on day 12 is late
under the first and in time under the second. -/
theorem conflict : GenuineConflict cantonal federal :=
  ⟨witness, collide_of_less_than_seven witness ⟨rfl, rfl, rfl⟩ (by decide),
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: a publication seven or more days after the three dailies, counted from there, lets one closing day meet both. -/
theorem no_collision_if_repeated_later (a : Advertisement) (h : a.threeDailiesDay + 7 ≤ a.pressDay) :
    ¬ Collide cantonal federal a :=
  fun ⟨_, _, hc⟩ => hc (a.pressDay + 8) ⟨rfl, show a.threeDailiesDay + 15 ≤ a.pressDay + 8 by omega⟩

end BihLaw.Findings.Bih1353
