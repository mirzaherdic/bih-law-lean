import BihLaw.Defeasible

/-!
# BIH-3168: half-time work after maternity leave, a mother without a condition, a father only while the mother works full time (state Zakon o radu u institucijama BiH čl. 38 st. 1, 2) vs no different treatment by sex in working conditions (state Zakon o zabrani diskriminacije čl. 2, 6)

Formalized in MH-2190. The result holds for a court in the anti-discrimination lawsuit and rests on two open terms.

**The labour law** ("ZoR"), čl. 38, in the wording of 88/23 (published 29. 12. 2023):
* st. 1: 'Nakon isteka porođajnog odsustva, žena s djetetom najmanje do jedne godine života ima pravo da radi polovinu punog radnog vremena, …'
* st. 2: 'Pravo iz stava 1. ovog člana može koristiti i zaposlenik - otac djeteta ako žena za to vrijeme radi u punom radnom vremenu …'
* čl. 42 st. 2: for the half not worked the employee has 'naknadu plate …, saglasno zakonu'.

**The a contrario reading.** St. 2 gives the father the right 'ako' the mother works full time; where she does not, he has no right and the employer may refuse. That much follows from the
condition. That the employer *must* refuse does not: čl. 7 forbids employers' acts to give less than the law, not more. So čl. 38 is written as a duty to grant the mother's request with
a permission to refuse the father's. The pair is therefore a permission conflict: an employer that grants both honours both laws, one that refuses him does what čl. 38 allows and the
discrimination law forbids.

**The discrimination law** ("ZZD"): čl. 2 st. 1, discrimination is 'svako različito postupanje … utemeljeno na stvarnim ili pretpostavljenim osnovama … spola'; čl. 2 st. 2, the ban applies to
'sve javne organe kao i na sva fizička ili pravna lica'; čl. 6 st. 1 tač. a, to 'rada i radnih uslova, … naknade'. Čl. 2 is from 59/09 and in part 66/16.

**Čl. 5 of the ZZD, open terms.** A difference made by a law is no discrimination if 'zasnovane na objektivnoj i razumnoj opravdanosti'; the measures of its list (tač. a, temporary special measures
for women; tač. g, family relations) are none if there is a 'razuman odnos proporcionalnosti'. Whether that is so here is for the court. The theorem supposes that the court finds neither.
For that: the right begins after maternity leave, so recovery from birth does not explain it; breastfeeding has a right of its own (čl. 39); čl. 38 is not temporary; a mother has the right
also when the father is at home. Against it: the lawmaker may protect mothers of small children (ZoR čl. 86b, 'u smislu člana 6. ovog zakona').

**Priority.** One legal order, one rank. ZoR čl. 38 is later (88/23) and narrower. ZZD čl. 24 st. 1: 'U slučaju neusaglašenosti drugih zakona s ovim zakonom u postupcima po ovom zakonu,
primjenjivat će se ovaj zakon.' So:
* *in the lawsuit of ZZD čl. 12* the clause points to the ZZD, the other two rules to the ZoR; they disagree, as in BIH-1600 (`conflict`);
* *when the employer decides* there is no such proceeding, and the ZoR prevails (`settled_outside_lawsuit`). The employer that refuses is covered by the law, and loses the lawsuit about it.
If the clause of 2009 did not bind the later lawmaker, the ZoR would prevail in the lawsuit too; that is the doubt BIH-1600 has.

**Other laws.** The state Zakon o ravnopravnosti spolova (32/10) forbids the same (čl. 12 st. 2, čl. 13 st. 1 tač. f, g) with the same kind of exception (čl. 2 st. 5, čl. 8). It has no clause on other laws
and is earlier than 88/23, so čl. 38 prevails over it. ZoR čl. 86d st. 2 (no unequal treatment by sex) stands in the same law as čl. 38, which is the narrower.
-/

namespace BihLaw.Findings.Bih3168

/-- A mother and a father, each employed in an institution of BiH, who ask for half-time work, in a lawsuit under ZZD čl. 12 about the refusal of one of them. -/
structure TwoParents where
  /-- both have a child under one year, and the maternity leave for it has ended -/
  childUnderOne : Bool
  /-- the mother of the father's child works full time during that time -/
  fathersWifeFullTime : Bool
  /-- nothing but sex tells the two apart in what matters for the right -/
  alikeButForSex : Bool
  /-- a doctor found that the father's child needs more care (čl. 38 st. 3; added in the cross-check, MH-2399) -/
  increasedCare : Bool
  deriving Repr

/-- Whose request is granted. -/
structure Granted where
  mother : Bool
  father : Bool
  deriving Repr

def zorSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o radu u institucijama Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 26/04, 7/05, 48/05, 60/10, 32/13, 93/17, 59/22, 88/23", article := "čl. 38 st. 1 i 2" }

def zzdSource (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o zabrani diskriminacije", gazette := "Službeni glasnik BiH 59/09, 66/16", article }

def justified : OpenTerm TwoParents :=
  { term := "zasnovane na objektivnoj i razumnoj opravdanosti", source := zzdSource "čl. 5", decidedBy := "the court deciding the lawsuit"
    why := "the law gives no criteria for the justification of a difference a law makes" }

def proportionate : OpenTerm TwoParents :=
  { term := "razuman odnos proporcionalnosti između sredstava koja se koriste i cilja koji se nastoji realizirati", source := zzdSource "čl. 5"
    decidedBy := "the court deciding the lawsuit", why := "a weighing of means and aim for the measures of the list" }

/-- ZoR čl. 38 st. 1 and 2 (quoted above). Conditions: a child under one year after maternity leave, and the father's wife does not work full time. Allowed: every decision that grants
the mother's request, whatever it says to the father. Exception, st. 3: 'Žena s djetetom ili zaposlenik - otac djeteta imaju pravo da rade polovinu punog radnog vremena dok dijete ne navrši
tri godine ako mu je, prema nalazu ovlaštenog doktora medicine, potrebna pojačana njega'; then the father has the right whatever the mother does. Dated by 88/23 (published 29. 12. 2023, in force on the eighth day). -/
def halfTime : Norm TwoParents Granted :=
  { source := zorSource
    enacted := 20240106
    scope := fun s => s.childUnderOne = true ∧ s.fathersWifeFullTime = false
    exceptions := [{ source := { zorSource with article := "čl. 38 st. 3" }, holds := fun s => s.increasedCare = true }]
    deontic := .permission fun _ c => c.mother = true }

/-- ZZD čl. 2 and 6 (quoted above), without the clause of čl. 24 st. 1. Conditions: none, the ban applies to all employers. Exceptions: čl. 5, both parts; for the second it is supposed that the measure
falls under the list. Compliant: two persons alike but for their sex are treated alike. -/
def equalOutside : Norm TwoParents Granted :=
  { source := zzdSource "čl. 2, čl. 6 st. 1 tač. a"
    enacted := 20160914
    scope := fun _ => True
    exceptions := [{ source := zzdSource "čl. 5", holds := fun s => justified.Holds s }, { source := zzdSource "čl. 5 tač. a do h", holds := fun s => proportionate.Holds s }]
    deontic := .duty fun s c => s.alikeButForSex = true → c.mother = c.father }

/-- The same in proceedings under the ZZD, where čl. 24 st. 1 puts it before other laws. -/
def equalInLawsuit : Norm TwoParents Granted :=
  { equalOutside with overrides := fun src => src.act ≠ "Zakon o zabrani diskriminacije" }

/-- A mother and a father whose spouses are both unemployed. -/
def witness : TwoParents := ⟨true, false, true, false⟩

theorem collide (h1 : ¬ justified.Holds witness) (h2 : ¬ proportionate.Holds witness) : Collide halfTime equalInLawsuit witness := by
  refine ⟨⟨⟨rfl, rfl⟩, fun e he => ?_⟩, ⟨trivial, ?_⟩, ⟨true, false⟩, rfl, fun h => Bool.noConfusion (h rfl)⟩
  · rw [List.mem_singleton.1 he]
    exact Bool.noConfusion
  intro e he
  have he' : e ∈ [_, _] := he
  rcases List.mem_cons.1 he' with h | h
  · rw [h]; exact h1
  · rw [List.mem_singleton.1 h]; exact h2

theorem special : PrevailsBy .specialis halfTime equalInLawsuit :=
  ⟨rfl, rfl, fun _ _ => trivial, ⟨false, false, false, false⟩, trivial, fun h => Bool.noConfusion h.1⟩

theorem clause : PrevailsBy .express equalInLawsuit halfTime :=
  Or.inr ⟨(by decide : "Zakon o radu u institucijama Bosne i Hercegovine" ≠ "Zakon o zabrani diskriminacije"), rfl, rfl⟩

/-- The witness in words: in one institution a mother and a father, each with a child of ten months and an unemployed spouse, ask to work half time. The institution grants her request, as it must, and
refuses his, as čl. 38 st. 2 lets it. He sues under ZZD čl. 12. Nothing but sex tells the two apart, so the ZZD forbids the refusal, unless the court finds the difference justified or
proportionate. In this lawsuit the ZZD puts itself first; the labour law is later and special. -/
theorem conflict (h1 : ¬ justified.Holds witness) (h2 : ¬ proportionate.Holds witness) : GenuineConflict halfTime equalInLawsuit :=
  ⟨witness, collide h1 h2, fun h => h.2 .express clause, fun h => h.2 .specialis special⟩

/-! ## Controls -/

/-- When the employer decides, outside any proceeding under the ZZD, the labour law prevails. -/
theorem settled_outside_lawsuit : Settled halfTime equalOutside := by
  refine ⟨⟨.specialis, rfl, rfl, rfl, special.2.2⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact not_moreSpecific_of (a := equalOutside) (b := halfTime) (t := ⟨false, false, false, false⟩) trivial (fun h => Bool.noConfusion h.1) h.2.2
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Rank.noConfusion h.2.1
    · exact h

/-- If the court finds the difference justified, nothing collides. -/
theorem no_collision_if_justified (s : TwoParents) (h : justified.Holds s) : ¬ Collide halfTime equalInLawsuit s :=
  not_collide_of_defeated_right ⟨_, List.mem_cons_self _ _, h⟩

/-- Where the child needs more care (čl. 38 st. 3) the father may not be refused, and nothing collides. -/
theorem no_collision_if_increased_care (s : TwoParents) (h : s.increasedCare = true) : ¬ Collide halfTime equalInLawsuit s :=
  not_collide_of_defeated_left ⟨_, List.mem_singleton.2 rfl, h⟩

/-- An employer that grants both requests honours both laws. -/
theorem both_granted (s : TwoParents) : (∃ p, halfTime.deontic = .permission p ∧ p s ⟨true, true⟩) ∧ ∃ f, equalInLawsuit.deontic = .duty f ∧ f s ⟨true, true⟩ :=
  ⟨⟨_, rfl, rfl⟩, _, rfl, fun _ => rfl⟩

end BihLaw.Findings.Bih3168
