import BihLaw.Defeasible

/-!
# BIH-3910: a business name of foreign words that are a member's trademark: allowed (RS Закон о привредним друштвима čl. 23 st. 2) vs outside the conditions for foreign words (RS Zakon o registraciji poslovnih subjekata čl. 12 st. 2)

Formalized in MH-2600.

**The company law** ("ZPD", 127/08 of 31. 12. 2008, in force on the eighth day, čl. 446; čl. 23 never amended), čl. 23 st. 2: 'Пословно име привредног друштва може бити и на страном језику, односно може да садржи и поједине стране ријечи, ако оне чине име,
односно пословно име ортака, члана или акционара или њихов робни или услужни жиг, односно ако су уобичајене у језику који је у службеној употреби, односно ако су у питању ријечи на такозваном мртвом језику.'

**The registration law** ("Reg"), čl. 12 st. 2, new in 1/26 (12. 1. 2026, in force on the eighth day): 'Poslovno ime može biti i na stranom jeziku, odnosno može sadržati strane riječi ako su ispunjeni jedan ili više sljedećih uslova: a) ako strane riječi
čine ime ili poslovno ime ortaka, člana ili akcionara; b) ako su uobičajene u jeziku koji je u službenoj upotrebi; v) ako su riječi sa takozvanog mrtvog jezika.' The trademark is not in the list.

**Is st. 2 of Reg a prohibition?** 'Može … ako su ispunjeni jedan ili više sljedećih uslova' allows foreign words under conditions, as the exception to st. 1 (a name in an official language). Where none is met the rule stays, and the court refuses a name not in accordance with
the law (Reg čl. 11 st. 3 tač. a, čl. 13 st. 3). An inference: as a bare permission it forbids nothing (`no_collision_if_only_permission`).

**Priority.** One legal order and rank, no clause of either on the other. Reg is later.
* ZPD governs companies, Reg every subject of entry (čl. 2 tač. b: also public institutions, public enterprises, cooperatives); its st. 2 says 'poslovno ime' without more. ZPD is narrower: *lex specialis* and *lex posterior* point opposite ways (`conflict`).
* Read after st. 1 ('poslovnog imena privrednog društva'), st. 2 of Reg may mean companies only. The trademark rule of ZPD is still the narrower one against a rule on all foreign words (`conflict_if_companies_only`).
* Only if the two lists are compared as wholes, both for companies, are the conditions equal; then the later prevails and the trademark is out (`settled_if_equal_lists`). Not taken: it needs both that Reg čl. 12 st. 2 means companies only and that the trademark rule is not compared by itself.

Outside the model: the other rules on names (ZPD čl. 16 to 22, exclusivity in Reg čl. 12 st. 3), which the witness meets.
-/

namespace BihLaw.Findings.Bih3910

open BihLaw

/-- A business name proposed for entry. -/
structure Name where
  /-- the subject is a company ('privredno društvo'), not another subject of entry -/
  company : Bool
  /-- the name is in a foreign language or has foreign words -/
  foreign : Bool
  /-- the words are the name or business name of a partner, member or shareholder -/
  memberName : Bool
  /-- the words are the trademark or service mark of one of them -/
  memberMark : Bool
  /-- usual in a language in official use -/
  usual : Bool
  /-- of a so-called dead language -/
  deadLanguage : Bool
  deriving Repr

/-- Whether the name is used and entered. -/
abbrev Used := Bool

def zpd : Source :=
  { jurisdiction := .rs, rank := .law, act := "Закон о привредним друштвима",
    gazette := "Službeni glasnik Republike Srpske 127/08, 58/09, 100/11, 67/13, 100/17, 82/19, 17/23, 45/25", article := "čl. 23 st. 2" }

def reg : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o registraciji poslovnih subjekata u Republici Srpskoj",
    gazette := "Službeni glasnik Republike Srpske 67/13, 15/16, 84/19, 1/26", article := "čl. 12 st. 2" }

/-- One of the three conditions of Reg čl. 12 st. 2. -/
def Listed (s : Name) : Prop := s.memberName = true ∨ s.usual = true ∨ s.deadLanguage = true

/-- ZPD čl. 23 st. 2 (quoted above). Conditions: a company, foreign words. Allowed: using them if they are listed or a member's mark. -/
def companyLaw : Norm Name Used :=
  { source := zpd, enacted := 20090108
    scope := fun s => s.company = true ∧ s.foreign = true
    deontic := .permission fun s u => u = true ∧ (Listed s ∨ s.memberMark = true) }

/-- Reg čl. 12 st. 2 (quoted above). Condition: foreign words, any subject of entry. Compliant: used only if one of the three conditions is met. -/
def registrationLaw : Norm Name Used :=
  { source := reg, enacted := 20260120
    scope := fun s => s.foreign = true
    deontic := .duty fun s u => u = true → Listed s }

/-- A company whose member owns a mark of invented English words: not the member's name, not usual, not of a dead language. -/
def witness : Name := ⟨true, true, false, true, false, false⟩

theorem not_listed : ¬ Listed witness := by simp [Listed, witness]

/-- Witness: the company wants the member's registered mark, made of invented English words, as its name. ZPD čl. 23 st. 2 allows it because the words are a member's mark; none of the three conditions of Reg čl. 12 st. 2 is met. ZPD is the narrower and earlier rule. -/
theorem conflict : GenuineConflict companyLaw registrationLaw :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl rfl,
      true, ⟨rfl, Or.inr rfl⟩, fun h => not_listed (h rfl)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => h.2, ⟨false, true, false, false, true, false⟩, rfl, fun h => Bool.noConfusion h.1⟩
      ⟨rfl, rfl, by simp [companyLaw, registrationLaw, zpd, reg], by decide, by decide⟩⟩

/-! ## The other readings -/

/-- Reg čl. 12 st. 2 for companies only. -/
def registrationCompanies : Norm Name Used :=
  { registrationLaw with scope := fun s => s.company = true ∧ s.foreign = true }

/-- The trademark rule of ZPD čl. 23 st. 2 alone. -/
def markRule : Norm Name Used :=
  { companyLaw with
    scope := fun s => s.company = true ∧ s.foreign = true ∧ s.memberMark = true
    deontic := .permission fun _ u => u = true }

/-- Also then: the trademark rule is narrower, the registration law later. -/
theorem conflict_if_companies_only : GenuineConflict markRule registrationCompanies :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩,
      true, rfl, fun h => not_listed (h rfl)⟩,
    unsettled_specialis_posterior
      ⟨rfl, rfl, fun _ h => ⟨h.1, h.2.1⟩, ⟨true, true, false, false, true, false⟩, ⟨rfl, rfl⟩, fun h => Bool.noConfusion h.2.2⟩
      ⟨rfl, rfl, by simp [markRule, companyLaw, registrationCompanies, registrationLaw, zpd, reg], by decide, by decide⟩⟩

/-- Not taken: whole list against whole list, both for companies only. The later law prevails. -/
theorem settled_if_equal_lists : Settled registrationCompanies companyLaw := by
  refine ⟨⟨.posterior, rfl, rfl, rfl, by simp [companyLaw, registrationCompanies, registrationLaw, zpd, reg], by decide, by decide⟩, ?_⟩
  intro β h
  cases β with
  | specialis => exact h.2.2.2.elim fun _ ⟨hb, ha⟩ => ha hb
  | posterior => exact absurd h.2.2.2.2 (by decide)
  | express => exact h.elim id (fun h => h.1)
  | superior =>
    rcases h.1 with h | h | h
    · exact absurd h.2 (by decide)
    · exact Jurisdiction.noConfusion h.1
    · exact h

/-- Reg čl. 12 st. 2 as a bare permission. -/
def onlyPermission : Norm Name Used :=
  { registrationLaw with deontic := .permission fun s u => u = true ∧ Listed s }

theorem no_collision_if_only_permission (s : Name) : ¬ Collide companyLaw onlyPermission s := fun h => h.2.2

/-- Words that meet one of the three conditions: both laws allow the name. -/
theorem no_collision_if_listed (s : Name) (h : Listed s) : ¬ Collide companyLaw registrationLaw s :=
  fun ⟨_, _, _, _, hn⟩ => hn (fun _ => h)

end BihLaw.Findings.Bih3910
