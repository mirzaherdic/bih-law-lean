import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3606: teaching, scientific or other compatible work of a judge of a Brčko court outside working hours: allowed (Zakon o VSTV čl. 83 st. 1) vs no other work at all during the mandate (Zakon o sudovima Brčko distrikta čl. 41 st. 3)

Formalized in MH-2439. The same ban in the Statute (čl. 73 st. 4) is BIH-2372.

* Zakon o Visokom sudskom i tužilačkom vijeću BiH (čl. 82 to 84 in the wording of 63/23) čl. 83 st. 1: 'Sudija ili tužilac može, van radnog
  vremena, biti uključen u akademske, nastavne, naučne, stručne, kulturne i druge aktivnosti koje su spojive sa sudijskom ili tužilačkom
  funkcijom i koje se ne mogu podvesti pod zabrane iz člana 82. ovog zakona.' St. 4: 'Sudija ili tužilac može ostvariti prihod za vršenje dodatnih
  aktivnosti iz stava (1) ovog člana.' Čl. 84 st. 1: at most 40 percent of the yearly net pay.
* Zakon o sudovima Brčko distrikta čl. 41 st. 3: 'Sudije ne mogu obavljati nikakvu drugu funkciju u javnom ili privatnom sektoru za vrijeme trajanja
  njihovog mandata, niti obavljati bilo koji drugi posao.'
* Zakon o sudovima čl. 38 st. 1: 'Odredbama Zakona o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine propisani su uslovi i mandat za
  vršenje sudijske funkcije, imenovanje sudija, disciplinska odgovornost sudija, privremeno udaljenje sudija od vršenja dužnosti, nespojivost
  dužnosti sudija s drugim dužnostima, prestanak mandata sudija, imunitet u vršenju funkcije i …'.
* Zakon o VSTV čl. 93: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u … Brčko Distriktu … moraju se uskladiti s ovim zakonom, a one
  odredbe koje nisu u skladu s ovim zakonom prestaju da važe.'

Modelling choices.
* Situation: paid work a judge of the District could take up. Conduct: it is done (`Bool`).
* **'Spojive'** is decided by the Council (čl. 85), so it is an `OpenTerm`.
* **Čl. 38 st. 1** names 'nespojivost dužnosti sudija s drugim dužnostima' among what the state law lays down. For immunity and discipline that
  reference is read as an exception of the law's own rules (BIH-3605, 3607), which keep a field beside it. Čl. 41 st. 3 speaks of
  judges only and of nothing but other functions and work: as an exception the reference would leave of it only what the state law
  forbids anyway. So it is not read so here; if it were, nothing would collide (`no_collision_if_reference_excepts`).
* **Čl. 93** is of 2004 and speaks of the laws in force; čl. 41 st. 3 is of 2007 (19/07). It is not taken as ended; if it were, nothing would
  collide (`no_collision_if_ended`).
* The laws of the District must agree with those of BiH (Statut čl. 1 st. 4): that names the norm to apply and settles nothing. Two legal orders:
  `unsettled_of_order_ne`.
* A ban stricter than a minimum would not collide; čl. 83 is a permission, not a minimum of bans.
-/

namespace BihLaw.Findings.Bih3606

/-- Paid work of a judge of the Basic or the Appellate Court of the District beside the office, during the mandate. -/
structure Work where
  /-- 'van radnog vremena'. -/
  outsideWorkingHours : Bool
  /-- Under one of the bans of čl. 82 st. 2 to 5 (party, discriminating organisation, attorney, notary, board, other public function). -/
  underBanOfArt82 : Bool
  /-- The year's pay for such work, in percent of the yearly net pay. -/
  payPercent : Nat
  deriving Repr, DecidableEq

/-- A provision of the District's law on courts. -/
def courts (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o sudovima Brčko distrikta BiH",
    gazette := "Službeni glasnik Brčko distrikta BiH 18/20 (prečišćeni tekst: 19/07, 39/09, 31/11)", article }

/-- A provision of the state law on the Council. -/
def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

/-- Whether the work is compatible with the office. -/
def compatible : OpenTerm Work :=
  { term := "spojive sa sudijskom ili tužilačkom funkcijom", source := stateLaw "čl. 83 st. 1",
    decidedBy := "the High Judicial and Prosecutorial Council, by a binding opinion (čl. 85)",
    why := "the law names kinds of activity but gives no test of compatibility" }

/-- State law čl. 83 st. 1 and 4 with čl. 84 st. 1 (quoted above). Conditions encoded: outside working hours; compatible; under no ban of čl. 82; at
most 40 percent. Permitted: the work is done. -/
def mayWork : Norm Work Bool :=
  { source := stateLaw "čl. 83 st. 1, 4"
    scope := fun w => w.outsideWorkingHours = true ∧ compatible.Holds w ∧ w.underBanOfArt82 = false ∧ w.payPercent ≤ 40
    deontic := .permission fun _ done => done = true }

/-- Čl. 41 st. 3 (quoted above). No condition beyond a judge in the mandate. Compliant: the work is not done. -/
def noOtherWork : Norm Work Bool :=
  { source := courts "čl. 41 st. 3"
    scope := fun _ => True
    deontic := .duty fun _ done => done = false }

/-- A judge of the Basic Court teaches at a law faculty in the evening for 20 percent of the yearly net pay. -/
def eveningTeaching : Work :=
  { outsideWorkingHours := true, underBanOfArt82 := false, payPercent := 20 }

/-- The evening teaching, if the Council holds it compatible: the state law allows it, the District's law forbids any other work. -/
theorem conflict (h : Determined [compatible] eveningTeaching) : GenuineConflict mayWork noOtherWork :=
  ⟨eveningTeaching,
   ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, h _ (List.Mem.head _), rfl, by decide⟩, Norm.applies_of_no_exceptions rfl trivial,
    true, rfl, Bool.noConfusion⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Čl. 38 st. 1 read as an exception of čl. 41 st. 3 for whatever the state law allows. -/
def byReference : Exception Work :=
  { source := courts "čl. 38 st. 1", holds := mayWork.scope }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_reference_excepts (w : Work) : ¬ Collide mayWork { noOtherWork with exceptions := [byReference] } w :=
  fun h => not_collide_of_defeated_right ⟨byReference, List.mem_singleton_self _, h.1.1⟩ h

/-- Čl. 93 of the state law read as having ended čl. 41 st. 3 so far as it differs. -/
def endedByArt93 : Exception Work :=
  { source := stateLaw "čl. 93", holds := mayWork.scope }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_ended (w : Work) : ¬ Collide mayWork { noOtherWork with exceptions := [endedByArt93] } w :=
  fun h => not_collide_of_defeated_right ⟨endedByArt93, List.mem_singleton_self _, h.1.1⟩ h

end BihLaw.Findings.Bih3606
