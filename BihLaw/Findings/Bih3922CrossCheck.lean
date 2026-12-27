import BihLaw.Defeasible

/-!
# BIH-3922, cross-check (MH-2613)

Second formalization, written from the articles alone: Zakon o preduzećima Brčko distrikta Bosne i Hercegovine
(49/11, 11/20), čl. 53 st. 4 against čl. 221 st. 2 (with čl. 199 st. 1 and 2).
-/

namespace BihLaw.Findings.Bih3922CrossCheck

/-- The person's function. All but `other` are an 'odgovorno lice': 'lice kojem je u preduzeću povjereno obavljanje
određenih poslova u vezi sa upravljanjem, vođenjem poslovanja ili rukovođenjem procesom rada' (čl. 2 tač. 8); čl. 53
applies to the supervisory board through čl. 220 and to both boards through čl. 162. -/
inductive Role where
  | jscManagement
  | jscSupervisory
  | otherResponsible
  | other
  deriving DecidableEq

inductive Fault where
  | none
  | ordinaryNegligence
  | grossNegligence
  | intent
  deriving DecidableEq

/-- An act or omission of a person in a company. -/
structure Act where
  role : Role
  /-- 'u svom svojstvu' -/
  inCapacity : Bool
  /-- contrary to the standards of conduct of čl. 53 (care of a good businessman, st. 1) -/
  breach : Bool
  fault : Fault
  /-- the company or the shareholders suffered damage -/
  damage : Bool

/-- What the person does about the damage. -/
inductive Response where
  | compensates
  | doesNot
  deriving DecidableEq

def src (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law, act := "Zakon o preduzećima Brčko distrikta Bosne i Hercegovine",
    gazette := "Službeni glasnik Brčko distrikta BiH 49/11, 11/20", article }

/-- 'učinjeno namjerno ili s grubom nepažnjom' -/
def Grave (s : Act) : Prop := s.fault = .intent ∨ s.fault = .grossNegligence

/-- Čl. 53 st. 4: 'Odgovorno lice nije odgovorno za aktivnosti koje preduzima ili propušta da preduzme u svom
svojstvu, osim: 1. ukoliko prekrši ili ne vrši svoje dužnosti u saglasnosti sa ovim članom i 2. ukoliko je kršenje
ili nevršenje dužnosti učinjeno namjerno ili s grubom nepažnjom.' The two points are joined by 'i': liability needs
both. The 'osim' stands in the paragraph itself, so it is part of its own conditions. Not liable: the person may
leave the damage uncompensated. -/
def notLiable : Norm Act Response :=
  { source := src "čl. 53 st. 4",
    scope := fun s => s.role ≠ .other ∧ s.inCapacity = true ∧ ¬ (s.breach = true ∧ Grave s),
    deontic := .permission fun _ c => c = .doesNot }

/-- Čl. 221 st. 2 (under the title 'Odgovornost za naknadu štete'): '… članovi uprave i nadzornog odbora odgovaraju
društvu i dioničarima za svako kršenje standarda ponašanja iz člana 53 ovog zakona.' Čl. 199 st. 2 says the same of
the management alone: 'solidarno odgovorni za štetu koju društvo pretrpi, postupanjem suprotno obavezama iz
prethodnog stava'. No degree of fault is asked. -/
def liableForEveryBreach : Norm Act Response :=
  { source := src "čl. 221 st. 2",
    scope := fun s => (s.role = .jscManagement ∨ s.role = .jscSupervisory) ∧ s.inCapacity = true ∧
      s.breach = true ∧ s.damage = true,
    deontic := .duty fun _ c => c = .compensates }

/-- A management member of a joint-stock company, acting as such, falls short of the care of a good businessman by
ordinary negligence and the company suffers damage. Čl. 53 st. 4 frees them (the breach is neither intended nor
grossly negligent); čl. 221 st. 2 makes them liable for every breach. The conditions cross: čl. 53 st. 4 also covers
other companies and conduct without a breach, čl. 221 st. 2 also grave breaches. -/
theorem conflict : GenuineConflict notLiable liableForEveryBreach := by
  refine ⟨⟨.jscManagement, true, true, .ordinaryNegligence, true⟩,
    ⟨Norm.applies_of_no_exceptions rfl ?_, Norm.applies_of_no_exceptions rfl ?_, ?_⟩, ?_⟩
  · simp [notLiable, Grave]
  · simp [liableForEveryBreach]
  · exact ⟨.doesNot, rfl, fun h => Response.noConfusion h⟩
  · refine unsettled_within_act_of_incomparable rfl ?_ ?_ (fun _ h => h) (fun _ h => h) (fun _ h => h)
      (fun _ h => h)
    · exact not_moreSpecific_of (t := ⟨.otherResponsible, true, false, .none, false⟩)
        (by simp [notLiable]) (by simp [liableForEveryBreach])
    · exact not_moreSpecific_of (t := ⟨.jscManagement, true, true, .intent, true⟩)
        (by simp [liableForEveryBreach]) (by simp [notLiable, Grave])

/-- The other way to write čl. 53 st. 4: a rule for every act of a responsible person, with its 'osim' as an
exception. -/
def notLiableAsGeneralRule : Norm Act Response :=
  { notLiable with
    scope := fun s => s.role ≠ .other ∧ s.inCapacity = true
    exceptions := [{ source := src "čl. 53 st. 4", holds := fun s => s.breach = true ∧ Grave s }] }

/-- Written so, čl. 221 st. 2 (the boards of a joint-stock company, a breach) is strictly narrower and prevails as
*lex specialis*: what `conflict` rests on is that the 'osim' belongs to the paragraph's own conditions. -/
theorem settled_as_general_rule : Settled liableForEveryBreach notLiableAsGeneralRule := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · rintro t ⟨hr, hc, _, _⟩
    refine ⟨?_, hc⟩
    rcases hr with hr | hr <;> rw [hr] <;> decide
  · exact ⟨⟨.otherResponsible, true, false, .none, false⟩, by simp [notLiableAsGeneralRule],
      by simp [liableForEveryBreach]⟩

end BihLaw.Findings.Bih3922CrossCheck
