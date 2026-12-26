import BihLaw.Defeasible

/-!
# BIH-3148: refugee or stateless person expelled before the status was recognised: the expulsion does not affect acquiring citizenship (RS evidence rulebook 86/14 čl. 7 st. 2) vs no expulsion ever imposed among the conditions the law keeps for them (Zakon o državljanstvu RS čl. 11 st. 1 tač. g with čl. 16 st. 1)

Formalized in MH-2174. Zakon o državljanstvu Republike Srpske (59/14); Правилник о начину прибављања доказа … (86/14).

* Law čl. 11 st. 1 tač. g: 'da mu nije izrečena mjera bezbjednosti protjerivanje stranca ili zaštitna mjera udaljavanje iz zemlje od strane nadležnog organa
  ustanovljenog Ustavom Bosne i Hercegovine ili Ustavom Republike Srpske'.
* Law čl. 16 st. 1: 'Lice bez državljanstva i lice koje ima status izbjeglice može steći državljanstvo Republike Srpske, bez ispunjavanja uslova iz člana 11.
  stav 1. t. b), v), đ), z) i i) ovog zakona, samo ako u statusu … ima neprekidan boravak … u trajanju od pet godina prije podnošenja zahtjeva.'
* Rulebook čl. 7 st. 2: 'Рјешење о протјеривању странаца из земље или заштитна мјера удаљавања из земље изречена од надлежног органа које је издато странцу из
  става 1. овог члана, прије признавања избјегличког статуса или привременог боравка из хуманитарних разлога за лице без држављанства, неће утицати на његово
  стицање држављанства.' St. 1: a foreigner who applied under čl. 16 of the law.

**Tač. g stays.** Čl. 16 frees from the points it names, and g is not one of them (the reading of BIH-2317, 2349 and 3145).

**Imposed, not in force.** The state law, tač. d, asks that the decision be 'još uvijek na snazi'; the RS law has no such words. So it does not matter whether the
measure lapsed or was lifted when the status was granted. Reading the words in changes nothing where the measure still stands (`conflict_if_in_force_read_in`).

**Which measures.** Both texts name the 'zaštitna mjera udaljavanje'. The law's other measure is 'mjera bezbjednosti protjerivanje stranca', the rulebook's a 'рјешење о
протјеривању'. Expulsion today is a measure the Service for Foreigners' Affairs imposes by a ruling (state Zakon o strancima čl. 105 st. 1 and 7: 'Protjerivanje je mjera
…'), and the criminal and misdemeanour laws in the corpus list neither measure (state KZ čl. 69, RS KZ čl. 72; Zakon o prekršajima BiH čl. 20, RS čl. 59). Tač. g is read
as reaching it: the rulebook čl. 2 has the proof of tač. g obtained from that Service. If tač. g meant only a court's measure, the ruling would bar nothing
(`no_collision_if_ruling_not_covered`), and the collision would be left to the measure both texts name (`conflict_protective_measure`).

**Priority.** A bylaw against the law it executes (its preamble names čl. 11 st. 3, 12 st. 2, 16 and 28 st. 2): ranks differ, neither gives way in its
text. Those articles let the minister regulate 'pribavljanje dokaza' in detail, not change a condition. This rule is about no proof: it takes a condition away.

Modelling choices.
* Conduct: whether the body passes over the measure. The other conditions, some of them open terms, are the same under both norms and are left out of both.
  The ground's own condition, five years in the status, is kept.
* A measure annulled as unlawful is outside: it may be read as never imposed. Minor children of such persons (čl. 16 st. 2) are left out.
-/

namespace BihLaw.Findings.Bih3148

open BihLaw

/-- The status on which the applicant relies. -/
inductive Status where
  | refugee
  | stateless
  deriving DecidableEq, Repr

inductive Kind where
  /-- a ruling on expulsion by the Service for Foreigners' Affairs -/
  | expulsionRuling
  /-- 'mjera bezbjednosti protjerivanje stranca', imposed by a criminal court -/
  | securityMeasure
  /-- 'zaštitna mjera udaljavanje iz zemlje' -/
  | protectiveMeasure
  deriving DecidableEq, Repr

/-- A measure imposed on the applicant by a competent body of BiH or Republika Srpska, and not annulled. -/
structure Measure where
  kind : Kind
  /-- issued before the refugee status, or the humanitarian stay of a stateless person, was granted -/
  beforeStatus : Bool
  /-- still in force -/
  inForce : Bool
  deriving DecidableEq, Repr

structure Applicant where
  status : Status
  /-- years of unbroken stay in Republika Srpska in that status before the request -/
  yearsInStatus : Nat
  measure : Measure
  deriving DecidableEq, Repr

def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o državljanstvu Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 59/14", article }

def rulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- The case both norms govern: an application on the ground of čl. 16 st. 1. -/
def OnTheGround (s : Applicant) : Prop := 5 ≤ s.yearsInStatus

/-- Law tač. g with čl. 16 st. 1 (quoted above); `bars` is what a reading asks of the measure. Conditions encoded: the ground of čl. 16 st. 1; such a measure
was imposed. Compliant: the body does not pass over it. -/
def noMeasureWith (bars : Measure → Prop) : Norm Applicant Bool :=
  { source := law "čl. 11 st. 1 tač. g"
    scope := fun s => OnTheGround s ∧ bars s.measure
    deontic := .duty fun _ passesOver => passesOver = false }

/-- Tač. g as written: any expulsion or removal ever imposed. -/
def noMeasure : Norm Applicant Bool := noMeasureWith fun _ => True

/-- Rulebook čl. 7 st. 2 (quoted above). Conditions encoded: an applicant on that ground; a ruling on expulsion or a protective measure of removal, issued
before the status was granted. Allowed: the body passes over it. -/
def noEffect : Norm Applicant Bool :=
  { source := rulebook "čl. 7 st. 2"
    scope := fun s => OnTheGround s ∧ s.measure.kind ≠ .securityMeasure ∧ s.measure.beforeStatus = true
    deontic := .permission fun _ passesOver => passesOver = true }

theorem genuine_of {bars : Measure → Prop} {s : Applicant} (hr : noEffect.scope s) (hl : (noMeasureWith bars).scope s) :
    GenuineConflict noEffect (noMeasureWith bars) :=
  ⟨s, ⟨Norm.applies_of_no_exceptions rfl hr, Norm.applies_of_no_exceptions rfl hl, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- Witness: a foreigner was expelled from BiH for a year by a ruling of the Service, the time ran out, was later recognised as a refugee, and has lived in
Bijeljina for five years since. The rulebook says that the expulsion has no effect; the law keeps 'no such measure imposed' among the conditions. -/
theorem conflict : GenuineConflict noEffect noMeasure :=
  genuine_of (s := ⟨.refugee, 5, ⟨.expulsionRuling, true, false⟩⟩) ⟨Nat.le_refl 5, by decide, rfl⟩ ⟨Nat.le_refl 5, trivial⟩

/-- The same with 'still in force' read into tač. g, for a measure that still stands. -/
theorem conflict_if_in_force_read_in : GenuineConflict noEffect (noMeasureWith fun m => m.inForce = true) :=
  genuine_of (s := ⟨.refugee, 5, ⟨.expulsionRuling, true, true⟩⟩) ⟨Nat.le_refl 5, by decide, rfl⟩ ⟨Nat.le_refl 5, rfl⟩

/-- The same for the measure both texts name, with tač. g kept to the two measures it names. -/
theorem conflict_protective_measure : GenuineConflict noEffect (noMeasureWith fun m => m.kind ≠ .expulsionRuling) :=
  genuine_of (s := ⟨.refugee, 5, ⟨.protectiveMeasure, true, false⟩⟩) ⟨Nat.le_refl 5, by decide, rfl⟩ ⟨Nat.le_refl 5, by decide⟩

/-- Control: on that narrow reading a ruling of the Service bars nothing under the law. -/
theorem no_collision_if_ruling_not_covered (s : Applicant) (h : s.measure.kind = .expulsionRuling) :
    ¬ Collide noEffect (noMeasureWith fun m => m.kind ≠ .expulsionRuling) s :=
  fun ⟨_, hl, _⟩ => hl.1.2 h

/-- Control: the rulebook does not pass over a measure issued after the status was granted. -/
theorem no_collision_if_measure_later (s : Applicant) (h : s.measure.beforeStatus = false) : ¬ Collide noEffect noMeasure s :=
  fun ⟨hr, _, _⟩ => Bool.noConfusion (h.symm.trans hr.1.2.2)

end BihLaw.Findings.Bih3148
