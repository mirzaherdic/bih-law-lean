import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-2372: paid work of a judge of a Brčko court beside the office: teaching, scientific and other activities allowed (Zakon o VSTV čl. 83 st. 1, 4) vs no other work of any kind (Statut Brčko distrikta čl. 73 st. 4)

Formalized in MH-1784.

Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine (čl. 82 to 84 as replaced by 63/23; čl. 18 tač. i names the courts and the prosecutor's
office of Brčko):
* čl. 83 st. 1: 'Sudija ili tužilac može, van radnog vremena, biti uključen u akademske, nastavne, naučne, stručne, kulturne i druge aktivnosti koje su
  spojive sa sudijskom ili tužilačkom funkcijom i koje se ne mogu podvesti pod zabrane iz člana 82. ovog zakona.'
* čl. 83 st. 4: 'Sudija ili tužilac može ostvariti prihod za vršenje dodatnih aktivnosti iz stava (1) ovog člana.'
* čl. 84 st. 1: 'Naknada za dodatne aktivnosti … ne smije na godišnjem nivou preći ukupni iznos od 40% njegove godišnje neto plaće'.
* čl. 82 bans incompatible functions (st. 1), political parties (st. 2), discriminating organisations (st. 3), work as an attorney or notary and seats on
  boards (st. 4) and any other public function (st. 5).
* čl. 85 st. 4: the Council's opinion on compatibility is binding.

Statut Brčko distrikta (revised text of 2008), čl. 73 st. 4: 'Sudije, tužioci, advokati Kancelarije za pravnu pomoć i pravobranioci ne mogu vršiti nikakvu
drugu javnu funkciju niti obavljati bilo koji drugi posao.'

Modelling choices.
* Situation: an activity a judge or prosecutor could take up. Conduct: it is carried on for pay (`Bool`).
* **'spojive'** is a judgment the Council makes (čl. 85), so it is an `OpenTerm`; the theorem takes it as a hypothesis.
* **'Posao'**. As written, 'bilo koji drugi posao' is any other work. The narrow reading, employment only, still reaches the witness, who teaches under an
  employment contract (`conflict_if_employment_only`); it would leave out a single paid lecture (`no_collision_single_lecture`).
* **Čl. 93** of the state law: 'Zakoni ili zakonske odredbe sadržane u zakonima koji su na snazi u … Brčko Distriktu … moraju se uskladiti s ovim zakonom, a one
  odredbe koje nisu u skladu s ovim zakonom prestaju da važe.' It speaks of laws, and the Statute sets itself apart from the District's laws (čl. 1 st. 4 'Zakoni
  i odluke svih vlasti Distrikta'; čl. 21 st. 3). The clause is also of 2004 and the Statute's text of 2008. So the ban is not taken as ended. If
  it were, nothing would collide (`no_collision_if_ended`).
* **Statut čl. 1 st. 4**: the laws of BiH 'direktno su primjenljivi' in the District, whose laws must conform to them. This names the norm to apply; it is no
  clause by which čl. 73 st. 4 itself gives way. Two legal orders: `unsettled_of_order_ne`. Were it such a clause, the pair would be settled for the state law
  (`settled_if_statute_yields`).
* A stricter rule beside a minimum would not collide. Čl. 83 is no minimum: it says what a judge may do.
-/

namespace BihLaw.Findings.Bih2372

inductive Holder where
  /-- A judge of the Basic or the Appellate Court, or a prosecutor, of the District (both texts). -/
  | judgeOrProsecutorOfBrcko
  /-- A judge or prosecutor elsewhere in BiH (state law only). -/
  | judgeOrProsecutorElsewhere
  /-- An attorney of the Legal Aid Office or a public attorney of the District (Statute only). -/
  | legalAidOrPublicAttorney
  deriving Repr, DecidableEq

/-- An activity beside the office. -/
structure Activity where
  holder : Holder
  /-- 'van radnog vremena'. -/
  outsideWorkingHours : Bool
  /-- One of the bans of čl. 82 st. 2 to 5: party, discriminating organisation, attorney, notary, board, other public function. -/
  underBanOfArt82 : Bool
  /-- The year's pay for such activities, in percent of the yearly net pay of the office. -/
  payPercent : Nat
  /-- It is done under an employment contract. -/
  employment : Bool
  deriving Repr, DecidableEq

def stateLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Zakon o Visokom sudskom i tužilačkom vijeću Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 25/04, 93/05, 48/07, 15/08, 63/23, 9/24, 50/24",
    article }

def statute (article : String) : Source :=
  { jurisdiction := .brcko, rank := .constitution,
    act := "Statut Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 17/08, 39/09 (prečišćeni tekst Stručne službe Skupštine, 14. 1. 2010.), 40/26 (Amandman I)",
    article }

/-- Whether the activity is compatible with the office. -/
def compatible : OpenTerm Activity :=
  { term := "spojive sa sudijskom ili tužilačkom funkcijom", source := stateLaw "čl. 83 st. 1",
    decidedBy := "the High Judicial and Prosecutorial Council, by a binding opinion (čl. 85)",
    why := "the law names kinds of activity but gives no test of compatibility" }

/-- State law čl. 83 st. 1 and 4 with čl. 84 st. 1 (quoted above). Conditions encoded: a judge or prosecutor anywhere in BiH; outside working hours;
compatible; under no ban of čl. 82; pay of at most 40 percent. Permitted: the activity is carried on for pay. -/
def mayEarn : Norm Activity Bool :=
  { source := stateLaw "čl. 83 st. 1, 4"
    scope := fun a => a.holder ≠ .legalAidOrPublicAttorney ∧ a.outsideWorkingHours = true ∧ compatible.Holds a ∧
      a.underBanOfArt82 = false ∧ a.payPercent ≤ 40
    deontic := .permission fun _ done => done = true }

/-- Statut čl. 73 st. 4 (quoted above). Condition encoded: a holder of one of the offices of the District. Compliant: the other work is not done. -/
def noOtherWork : Norm Activity Bool :=
  { source := statute "čl. 73 st. 4"
    scope := fun a => a.holder ≠ .judgeOrProsecutorElsewhere
    deontic := .duty fun _ done => done = false }

/-- A judge of the Basic Court teaches at a law faculty in the evening, under a part-time contract, for 20 percent of the judge's yearly net pay. -/
def eveningTeaching : Activity :=
  { holder := .judgeOrProsecutorOfBrcko, outsideWorkingHours := true, underBanOfArt82 := false, payPercent := 20, employment := true }

theorem mayEarn_applies (h : Determined [compatible] eveningTeaching) : mayEarn.applies eveningTeaching :=
  Norm.applies_of_no_exceptions rfl ⟨by decide, rfl, h _ (List.Mem.head _), rfl, by decide⟩

/-- The evening teaching, if the Council holds it compatible: the state law allows it for pay, the Statute forbids any other work. -/
theorem conflict (h : Determined [compatible] eveningTeaching) : GenuineConflict mayEarn noOtherWork :=
  ⟨eveningTeaching, ⟨mayEarn_applies h, Norm.applies_of_no_exceptions rfl (fun h => Holder.noConfusion h), ⟨true, rfl, Bool.noConfusion⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- 'Posao' read as employment only. -/
def noOtherEmployment : Norm Activity Bool :=
  { noOtherWork with scope := fun a => a.holder ≠ .judgeOrProsecutorElsewhere ∧ a.employment = true }

/-- Control: the conflict stands on the narrow reading too. -/
theorem conflict_if_employment_only (h : Determined [compatible] eveningTeaching) : GenuineConflict mayEarn noOtherEmployment :=
  ⟨eveningTeaching, ⟨mayEarn_applies h, Norm.applies_of_no_exceptions rfl ⟨by decide, rfl⟩, ⟨true, rfl, Bool.noConfusion⟩⟩,
   unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: on that reading work without an employment contract, such as a single paid lecture, is outside the ban. -/
theorem no_collision_single_lecture (a : Activity) (he : a.employment = false) : ¬ Collide mayEarn noOtherEmployment a :=
  fun ⟨_, hb, _⟩ => Bool.noConfusion (he.symm.trans hb.1.2)

/-- Čl. 93 of the state law read as having ended the ban for judges and prosecutors. -/
def endedByArt93 : Exception Activity :=
  { source := stateLaw "čl. 93", holds := fun a => a.holder = .judgeOrProsecutorOfBrcko }

/-- Control: on that reading nothing collides. -/
theorem no_collision_if_ended (a : Activity) : ¬ Collide mayEarn { noOtherWork with exceptions := [endedByArt93] } a := by
  intro ⟨ha, hb, _⟩
  have h1 := ha.1.1
  have h2 := hb.1
  have h3 := hb.2 _ (List.Mem.head _)
  cases a with
  | mk holder _ _ _ _ => cases holder with
    | judgeOrProsecutorOfBrcko => exact h3 rfl
    | judgeOrProsecutorElsewhere => exact h2 rfl
    | legalAidOrPublicAttorney => exact h1 rfl

/-- Control: were čl. 1 st. 4 of the Statute a clause by which its own provisions give way to the laws of BiH, the pair would be settled. -/
theorem settled_if_statute_yields :
    Settled mayEarn { noOtherWork with yields := fun src => src.jurisdiction = .state } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.1 (by show ¬ (Jurisdiction.brcko = Jurisdiction.state); decide)
  | posterior => exact absurd hp.1 (by show ¬ (Jurisdiction.brcko = Jurisdiction.state); decide)
  | superior =>
    rcases hp.1 with h | h | h
    · exact absurd h.1 (by show ¬ (Jurisdiction.brcko = Jurisdiction.state); decide)
    · exact absurd h.1 (by show ¬ (Jurisdiction.brcko = Jurisdiction.state); decide)
    · exact h
  | express =>
    cases hp with
    | inl h => exact h
    | inr h => exact h.1

end BihLaw.Findings.Bih2372
