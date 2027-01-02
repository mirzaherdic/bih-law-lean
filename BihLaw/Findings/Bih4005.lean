import BihLaw.Findings.Bih3999

/-!
# BIH-4005: a weapon owner in Bosansko-podrinjski kanton Goražde convicted of an offence, also with a fine or a suspended sentence, loses the weapon papers and the approval and is refused a new one (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 10 st. 4 tač. c, čl. 20 st. 4, čl. 25 st. 1, čl. 50 st. 1) vs no legal consequence can follow a fine or a suspended sentence, and a ban on acquiring a permit lasts at most ten years (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. c, čl. 119 st. 2)

Formalized in MH-3530, with the shared model of BIH-3999 (`BihLaw/Findings/Bih3999.lean`: the situation type, the federal norms with their quotes, the answers
to the common questions, the readings not taken). This module adds the cantonal law.

**The cantonal law.** Закон о набављању, држању и ношењу оружја и муниције, Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23.
* čl. 10 st. 4 tač. c: 'да није у Босни и Херцеговини правоснажно осуђено за кривично дјело, осим за кривично дјело против безбједности јавног саобраћаја'.
* čl. 19 st. 3: who applies with a valid 'оружни лист' for a weapon of the same kind has no conditions checked.
* čl. 20 st. 4: 'На основу писменог приједлога комисије …, физичком лицу које не испуњава услове из члана 10. овог Закона надлежна полицијска управа издаје рјешење
  којим се одбија захтјев'.
* čl. 25 st. 1: the approval is taken 'ако након издавања одобрења наступи неки од случајева који би био у супротности с условима прописаним у члану 10. став (4)
  тачке а), ц), …, што цијени комисија из члана 19.'
* čl. 50 st. 1: 'Надлежна полицијска управа ће донијети рјешење о одузимању оружја и муниције и исправа о оружју од физичког лица ако наступи неки од случајева који
  би били у супротности са условима утврђеним у члану 10. став (4) тачке а), ц), …'.
* čl. 2 st. 3: the law does not cover the named services 'по прописима своје службе'.

Every traffic offence is left out. **The commission**: under čl. 25 st. 1 it judges whether a case has arisen. Whether somebody is finally convicted is a fact, so this is
read as finding it, not as weighing the person (`conflict_approval`). If the commission could let a conviction pass, the loss of the approval would be its own
decision and no legal consequence, and nothing would collide there (`Bih3999.no_conflict_if_not_consequence`). The finding rests on čl. 50 st. 1, which names no
commission.

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih4005

open BihLaw Bih1792 Bih3999

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

/-- čl. 50 st. 1 with čl. 10 st. 4 tač. c. Conditions: the owner has the papers; convicted since, not of a traffic offence. -/
def papersTaken : Norm Person Measure := loss (bpk "čl. 50 st. 1") (bpk "čl. 2 st. 3") .weaponPapers (NotMet AnyTraffic)

/-- čl. 25 st. 1 with čl. 10 st. 4 tač. c. The same for an approval not yet used. -/
def approvalTaken : Norm Person Measure := loss (bpk "čl. 25 st. 1") (bpk "čl. 2 st. 3") .approval (NotMet AnyTraffic)

/-- čl. 20 st. 4 with čl. 10 st. 4 tač. c. Conditions: an application; convicted, as above. Exception: čl. 19 st. 3. -/
def applicationRefused : Norm Person Decision :=
  refusal (bpk "čl. 20 st. 4") (bpk "čl. 2 st. 3") (NotMet AnyTraffic) [unchecked (bpk "čl. 19 st. 3")]

/-- The witness in words: the adult owner of a hunting weapon with valid papers is fined for theft by a judgment that has just become final; nothing else
speaks against them. čl. 50 st. 1 orders the police to take the papers because čl. 10 st. 4 tač. c is no longer met; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. c lets
no such consequence follow a fine. -/
theorem conflict : GenuineConflict noLoss papersTaken :=
  owner_conflict "Bosansko-podrinjski" rfl (by simp [AnyTraffic]) .weaponPapers .fine trivial (by decide)

/-- The same owner with a suspended sentence. -/
theorem conflict_suspended : GenuineConflict noLoss papersTaken :=
  owner_conflict "Bosansko-podrinjski" rfl (by simp [AnyTraffic]) .weaponPapers .suspended trivial (by decide)

/-- A person fined for theft who holds an approval not yet used. -/
theorem conflict_approval : GenuineConflict noLoss approvalTaken :=
  owner_conflict "Bosansko-podrinjski" rfl (by simp [AnyTraffic]) .approval .fine trivial (by decide)

/-- A person without weapon papers who paid a fine a year ago applies for an approval. -/
theorem conflict_refusal_after_fine : GenuineConflict (onPerson noConsequence) applicationRefused :=
  refusal_after_fine "Bosansko-podrinjski" rfl (by simp [AnyTraffic]) (unchecked_fails _ _)

/-- A person without weapon papers who served six years for robbery eleven years ago applies for an approval; whether or not the bar is a legal consequence. -/
theorem conflict_refusal_after_prison (isConsequence : Bool) :
    GenuineConflict (onPerson (rehabilitationUnder ⟨isConsequence, true⟩)) applicationRefused :=
  refusal_after_prison isConsequence "Bosansko-podrinjski" rfl (by simp [AnyTraffic]) (unchecked_fails _ _)

end BihLaw.Findings.Bih4005
