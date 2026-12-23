import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1290: a school that uses a textbook the minister has not approved: fined 5.000–10.000 KM (ŽZH Zakon o udžbenicima čl. 27 st. 1) vs 1.000–10.000 KM (Zakon o odgoju i obrazovanju u osnovnoj školi čl. 102 st. 2 tač. e, Zakon o odgoju i obrazovanju u srednjoj školi čl. 111 st. 2 tač. d): settled for the school laws

Formalized in MH-940, on the shape of the certified BIH-0274 (two fine ranges for one offence).

Modelling choices.
* Situation: a school of the canton in which some teaching material is in use. Conduct: the fine imposed on the school, in KM.
* The school laws' range is the permission to fine any amount in it, the textbook law's range the duty to stay within it, as in
  BIH-0274. The ranges share 5.000–10.000 KM; a fine of 1.500 KM is allowed by the school laws and below the textbook law's floor.
* 'u suprotnosti sa čl. 15. stavak 1.' is read as: in use without the minister's decision that article speaks of. 'i čl. 25.' is
  read as a second case (use against the binding recommendation), not a further condition.
* Dates: the textbook law was published on 3. 3. 2009, both school laws on 16. 11. 2017; each entered into force on the eighth day
  after publication (textbook law čl. 33; primary law čl. 107, secondary law čl. 116). 11/24 changed none of the three fines.
-/

namespace BihLaw.Findings.Bih1290

/-- The two kinds of school the textbook law covers (čl. 1). -/
inductive School where
  | primary
  | secondary
  deriving DecidableEq, Repr

/-- Teaching material in use in a school of the canton. -/
structure Use where
  school : School
  /-- It is a textbook ('udžbenik'), not another teaching aid ('nastavno sredstvo'). -/
  textbook : Bool
  /-- The minister approved its use (textbook law čl. 15 st. 1). -/
  approved : Bool
  /-- It departs from the binding recommendation or the choice made for the year (textbook law čl. 25). -/
  againstChoice : Bool
  deriving Repr

/-- Conduct: the fine imposed on the school, in KM. -/
abbrev FineKM := Nat

def src (act gazette article : String) : Source :=
  { jurisdiction := .canton "Zapadnohercegovački", rank := .law, act, gazette, article }

/-- Textbook law čl. 27 st. 1: 'Novčanom kaznom od 5.000,00 do 10.000,00 KM, kaznit će se za prekršaj, obrazovna ustanova u kojoj je
u uporabi udžbenik ili nastavno sredstvo koje je u suprotnosti sa čl. 15. stavak 1. i čl. 25. ovog Zakona.'

Conditions encoded: a textbook or teaching aid in use without approval, or against čl. 25, in either kind of school.
Compliant: a fine from 5.000 to 10.000 KM. -/
def textbookLaw : Norm Use FineKM :=
  { source := src "Zakon o udžbenicima i drugim nastavnim sredstvima za osnovne i srednje škole u Županiji Zapadnohercegovačkoj"
      "Narodne novine Županije Zapadnohercegovačke 3/09, 11/24" "čl. 27 st. 1"
    enacted := 20090311
    scope := fun s => s.approved = false ∨ s.againstChoice = true
    deontic := .duty fun _ c => 5000 ≤ c ∧ c ≤ 10000 }

/-- Primary law čl. 102 st. 2 tač. e: 'Novčanom kaznom od 1000,00 KM do 10000,00 KM kaznit će se za prekršaj škola kao pravna osoba:
… e) ako se u školi upotrebljavaju udžbenici koje nije odobrio ministar (članak 41.)'

Conditions encoded: a primary school, a textbook in use, not approved. Allowed: any fine from 1.000 to 10.000 KM. -/
def primaryLaw : Norm Use FineKM :=
  { source := src "Zakon o odgoju i obrazovanju u osnovnoj školi" "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
      "čl. 102 st. 2 tač. e"
    enacted := 20171124
    scope := fun s => s.school = .primary ∧ s.textbook = true ∧ s.approved = false
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 10000 }

/-- Secondary law čl. 111 st. 2 tač. d: 'Novčanom kaznom od 1000,00 KM do 10000,00 KM kaznit će se za prekršaj škola kao pravna
osoba: … d) ako se u školi upotrebljavaju udžbenici koje nije odobrio ministar - članak 49.'

Conditions encoded: a secondary school, a textbook in use, not approved. Allowed: any fine from 1.000 to 10.000 KM. -/
def secondaryLaw : Norm Use FineKM :=
  { source := src "Zakon o odgoju i obrazovanju u srednjoj školi" "Narodne novine Županije Zapadnohercegovačke 20/17, 11/24"
      "čl. 111 st. 2 tač. d"
    enacted := 20171124
    scope := fun s => s.school = .secondary ∧ s.textbook = true ∧ s.approved = false
    deontic := .permission fun _ c => 1000 ≤ c ∧ c ≤ 10000 }

/-- An unapproved textbook in use in a school of kind `k`. -/
def witness (k : School) : Use := { school := k, textbook := true, approved := false, againstChoice := false }

/-- The ranges do collide: a fine of 1.500 KM is allowed by the primary law and too low for the textbook law. -/
theorem collide_primary : Collide primaryLaw textbookLaw (witness .primary) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (.inl rfl),
    ⟨1500, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩⟩

theorem collide_secondary : Collide secondaryLaw textbookLaw (witness .secondary) :=
  ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl⟩, Norm.applies_of_no_exceptions rfl (.inl rfl),
    ⟨1500, ⟨by decide, by decide⟩, fun h => absurd h.1 (by decide)⟩⟩

/-- *Lex posterior*: the school law is the later act of the same order and rank. -/
theorem posterior_primary : PrevailsBy .posterior primaryLaw textbookLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

theorem posterior_secondary : PrevailsBy .posterior secondaryLaw textbookLaw :=
  ⟨rfl, rfl, by decide, by decide, by decide⟩

/-- *Lex specialis* points the same way: every case of the school law is one of the textbook law, which also covers the other kind
of school, other teaching aids and čl. 25. -/
theorem specialis_primary : PrevailsBy .specialis primaryLaw textbookLaw :=
  ⟨rfl, rfl, fun _ h => .inl h.2.2, ⟨witness .secondary, .inl rfl, fun h => School.noConfusion h.1⟩⟩

theorem specialis_secondary : PrevailsBy .specialis secondaryLaw textbookLaw :=
  ⟨rfl, rfl, fun _ h => .inl h.2.2, ⟨witness .primary, .inl rfl, fun h => School.noConfusion h.1⟩⟩

/-- No rule points to the textbook law. -/
theorem settled_primary : Settled primaryLaw textbookLaw := by
  refine ⟨⟨.posterior, rfl, posterior_primary⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 (witness .secondary) (.inl rfl)).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

theorem settled_secondary : Settled secondaryLaw textbookLaw := by
  refine ⟨⟨.posterior, rfl, posterior_secondary⟩, ?_⟩
  intro β hp
  cases β with
  | specialis =>
    exact absurd (hp.2.2.1 (witness .primary) (.inl rfl)).1 (by decide)
  | posterior => exact absurd hp.2.2.2.2 (by decide)
  | superior =>
    obtain ⟨h, _⟩ := hp
    rcases h with ⟨_, h⟩ | ⟨h, _⟩ | h
    · exact absurd h (by decide)
    · exact Jurisdiction.noConfusion h
    · exact h
  | express =>
    rcases hp with h | ⟨h, _⟩
    · exact h
    · exact h

/-- The rejection of BIH-1290: for both kinds of school the school law's range is the one to apply. -/
theorem settled : Settled primaryLaw textbookLaw ∧ Settled secondaryLaw textbookLaw :=
  ⟨settled_primary, settled_secondary⟩

theorem not_genuine (s : Use) :
    ¬ GenuineConflictAt primaryLaw textbookLaw s ∧ ¬ GenuineConflictAt secondaryLaw textbookLaw s :=
  ⟨not_genuine_of_settled (.inl settled_primary), not_genuine_of_settled (.inl settled_secondary)⟩

end BihLaw.Findings.Bih1290
