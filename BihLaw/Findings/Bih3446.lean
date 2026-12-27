import BihLaw.Findings.Bih3429

/-!
# BIH-3446: Person in Bosansko-podrinjski kanton Goražde charged with an offence punishable by up to five years: approval to acquire a weapon refused, and an approval or weapon already held taken away, once the indictment is confirmed (Zakon o nabavljanju, držanju i nošenju oružja i municije čl. 10 st. 4 tač. d, čl. 25 st. 1, čl. 50 st. 1) vs consequences of proceedings begin only with the convicting judgment (FBiH Zakon o krivičnom postupku čl. 19)

Formalized in MH-2436. Cantonal act: Закон о набављању, држању и ношењу оружја и муниције (Službene novine Bosansko-podrinjskog kantona Goražde 10/17,
13/19, 11/21, 16/23). Federal act: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", Službene novine Federacije BiH 35/03 to 74/20),
an unofficial consolidation in `corpus/`.

* čl. 10 st. 3: 'Надлежна полицијска управа издаће физичком лицу одобрење за набављање оружја категорије Б уколико испуњава опште и посебне услове.'
* čl. 10 st. 4 tač. d: 'да против њега у Босни и Херцеговини није потврђена оптужница, осим за кривична дјела против безбједности јавног саобраћаја'
* čl. 25 st. 1: 'Одобрење за набављање оружја физичком лицу ће да сеодузме ако након издавања одобрења наступи неки од случајева који би био у
  супротности с условима прописаним у члану 10. став (4) тачке а), ц), д), е), ф) и г)'
* čl. 50 st. 1: 'Надлежна полицијска управа ће донијети рјешење о одузимању оружја и муниције и исправа о оружју од физичког лица ако наступи неки од
  случајева који би били у супротности са условима утврђеним у члану 10. став (4) тачке а), ц), д), е), ф) и г)'

**Shared parts.** The person, the decision, the norm of ZKP čl. 19 (quoted there), its exception, the lemmas, **the decision that a bar on a permit is
a 'ograničenje određenih prava'** and the controls on the other readings are in `BihLaw/Findings/Bih3299.lean`; the cases, the exceptions, the witness
and the controls of the weapons laws in `BihLaw/Findings/Bih3429.lean`.

**Two cases.** The applicant (`conflict`) needs that decision; on the reading that čl. 19 covers only rights already held it falls
(`Bih3429.no_conflict_applicant_on_narrow_reading`). Who already has the approval or the weapon loses it on the same condition, and there the conflict
stays on both readings (`conflict_withdrawal_on_narrow_reading`).

**The act names the confirmed indictment.** It sets the day itself, so čl. 19 cannot be read as giving the first day of the bar (the way out in
BIH-3311, MH-2421).

**An investigation** is in this act only one of the circumstances of tač. g that may point to misuse; it weighs the case and is not claimed. Offences
in another state are left out: the ZKP does not govern proceedings there. In čl. 25 the commission establishes whether the case has come about ('што
цијени комисија'); with a confirmed indictment nothing is left to weigh.

**A measure of public safety?** The act has its own ground for persons who may misuse a weapon, weighed on the circumstances. This point weighs
nothing: the state of the proceedings suffices. So it is read as a consequence of the proceedings; the other view is `Bih3299.no_conflict_if_outside`.

**Persons exempt**: čl. 2 st. 3 (the armed forces, police officers and the other services named, when they hold weapons 'по прописима своје службе')
is an exception; the witness is not one of them.

**Other grounds** of the act honour both laws (`Bih3299.no_collision_with_other_ground`). The witness has none; an offence of negligence does not
itself point to 'agresivno i ekscesno ponašanje'.
-/

namespace BihLaw.Findings.Bih3446

open BihLaw Bih3299 Bih3429

def bpk (article : String) : Source :=
  { jurisdiction := .canton "Bosansko-podrinjski", rank := .law, act := "Закон о набављању, држању и ношењу оружја и муниције",
    gazette := "Službene novine Bosansko-podrinjskog kantona Goražde 10/17, 13/19, 11/21, 16/23", article }

/-- The norm of čl. 10 st. 4 tač. d. Conditions: an applicant; the case the point excludes; no exception. The second exception (added in MH-2520): who
has a valid certificate for a weapon acquired under an approval and applies for one of the same kind; 'неће се проводити поступак за утврђивање општих
и посебних услова из члана 10'. -/
def refusal : Norm Person Decision := bar (bpk "čl. 10 st. 4 tač. d") (Applicant IndictedNotTraffic)
  [service (bpk "čl. 2 st. 3"), unchecked (bpk "čl. 19 st. 3")]

/-- čl. 25 st. 1. Conditions: a person to whom the approval was issued; the case the point excludes has come about. -/
def approvalWithdrawn : Norm Person Decision := bar (bpk "čl. 25 st. 1") (Holder IndictedNotTraffic) [service (bpk "čl. 2 st. 3")]

/-- čl. 50 st. 1. Conditions: a person who has the weapon and its document; the case the point excludes has come about. -/
def weaponTaken : Norm Person Decision := bar (bpk "čl. 50 st. 1") (Holder IndictedNotTraffic) [service (bpk "čl. 2 st. 3")]

/-- The witness in words: the indictment of a person who applies for the approval is confirmed for a grave bodily injury by negligence, punishable by up to three years, not in traffic. There is no detention, no ban by the
court, no judgment, and every other condition is met. The point closes the approval; under ZKP čl. 19 such a consequence begins only on the day of the convicting judgment. -/
theorem conflict : GenuineConflict refusal (notBefore .anyRight) :=
  ⟨negligent, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_exception _ _ rfl rfl), unsettled rfl _ _⟩

/-- The same indictment of a person to whom the approval was issued before: it is taken away. -/
theorem conflict_approval_withdrawn : GenuineConflict approvalWithdrawn (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- The same indictment of a person who has the weapon and its document: both are taken away. -/
theorem conflict_weapon_taken : GenuineConflict weaponTaken (notBefore .anyRight) :=
  ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ trivial rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩

/-- Control: the withdrawals also collide on the reading that čl. 19 covers only rights already held. -/
theorem conflict_withdrawal_on_narrow_reading :
    GenuineConflict approvalWithdrawn (notBefore .heldRight) ∧ GenuineConflict weaponTaken (notBefore .heldRight) :=
  ⟨⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩,
    ⟨negligentHolder, collision ⟨rfl, rfl, rfl⟩ rfl rfl rfl rfl rfl rfl (no_service _ rfl), unsettled rfl _ _⟩⟩

end BihLaw.Findings.Bih3446
