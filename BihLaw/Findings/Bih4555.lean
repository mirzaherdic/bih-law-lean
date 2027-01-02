import BihLaw.Defeasible

/-!
# BIH-4555 (candidate): public school in Kanton Sarajevo hiring without a competition under collective agreements (Zakon 27/24 čl. 99 st. 9; Pravilnik 8/25 čl. 7 st. 1) vs admission only after the mandatory public notice (FBiH Zakon o radu čl. 20a st. 2)

Formalized in MH-3828, beside BIH-0050 and BIH-1470.

* School law (Službene novine Kantona Sarajevo 27/24) čl. 99 st. 9: 'Izuzetno, radni odnos može se zasnovati ugovorom o radu na određeno ili na
  neodređeno vrijeme i bez javnog konkursa u skladu sa kolektivnim ugovorom.'
* Rulebook (8/25, 37/25, 16/26) čl. 7 st. 1: 'Radni odnos na određeno i neodređeno vrijeme se može zasnovati i bez objavljivanja konkursa na način
  i pod uslovima definisanim važećim kolektivnim ugovorima …'.
* Labour law (26/16, 89/18, 23/20, 44/22, 39/24) čl. 20a st. 2: 'u javnim ustanovama … čiji je osnivač Federacija, kanton, grad ili općina …
  prijem u radni odnos vrši se nakon provedene procedure obaveznog javnog oglašavanja za prijem u radni odnos.' Čl. 1: the law governs 'ako
  drugim zakonom ili međunarodnim ugovorom nije drugačije određeno'.

**The open question: is a special cantonal law a 'drugi zakon' of čl. 1?** In BIH-0050 and BIH-1470 a decree waived the notice, and the clause
does not speak of decrees. Here a law does.
* If it is one, čl. 20a gives way to čl. 99 st. 9 and nothing collides, for the rulebook that repeats it either
  (`no_collision_if_other_law`). For this: čl. 1 does not say 'federalnim zakonom'; BIH-1320 keeps only a cantonal *general labour law* out
  of the clause; čl. 99 st. 9 plainly determines otherwise.
* If it is not, the conflict is genuine (`conflict`, `conflict_rulebook`). For this: the labour law writes 'propis kantona' beside 'zakon' where it
  gives way to a canton (čl. 33, 40 st. 1, 53 st. 6, 63 st. 1, 81), čl. 20a names the institutions of the cantons and leaves the cantons only
  the 'postupak prijema' (st. 4), and čl. 181 orders them to align their regulations.
No clause decides, so both are proved and the finding stays a candidate, as BIH-2495.

**The collective agreements are not in the corpus.** That one of them names a case with a new admission is a condition of the witness, not a
fact read. The rulebook supposes it: čl. 7 st. 2 lets pensioners, who are not in employment, be engaged 'na način i pod uslovima utvrđenim u
stavu (1)'. The taking over of a redundant worker from the list (čl. 99 st. 2, 3) is not modelled.
-/

namespace BihLaw.Findings.Bih4555

open BihLaw

/-- The two readings of 'drugim zakonom' in čl. 1 of the labour law. -/
inductive OtherLaw where
  /-- federal laws only -/
  | federalOnly
  /-- also a special law of a canton -/
  | specialCantonal
  deriving DecidableEq, Repr

/-- A school in the Canton about to employ someone. -/
structure Hiring where
  /-- the school is a public institution founded by the Canton (rulebook čl. 1 st. 1; not a church school, st. 2) -/
  cantonalPublic : Bool
  /-- a new admission to employment ('prijem u radni odnos') -/
  newAdmission : Bool
  /-- a collective agreement in force names the case as one without a competition -/
  agreementCase : Bool
  deriving Repr

/-- Whether the public notice was carried out before the admission. -/
abbrev Notice := Bool

/-- School law čl. 99 st. 9 (quoted above). Condition: a case of the collective agreement. Allows: employment without the notice. -/
def schoolLaw : Norm Hiring Notice :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .law,
        act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 27/24", article := "čl. 99 st. 9" }
    scope := fun h => h.agreementCase = true
    deontic := .permission fun _ notice => notice = false }

/-- Rulebook čl. 7 st. 1 (quoted above), with čl. 1. Conditions: a public school of the Canton; a case of the agreement. -/
def rulebook : Norm Hiring Notice :=
  { source :=
      { jurisdiction := .canton "Sarajevo", rank := .bylaw,
        act := "Pravilnik za prijem radnika u radni odnos u osnovnim i srednjim školama kao javnim ustanovama na području Kantona Sarajevo",
        gazette := "Službene novine Kantona Sarajevo 8/25, 37/25, 16/26", article := "čl. 7 st. 1" }
    enacted := 20250228
    scope := fun h => h.cantonalPublic = true ∧ h.agreementCase = true
    deontic := .permission fun _ notice => notice = false }

def labourLaw (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o radu",
    gazette := "Službene novine Federacije BiH 26/16, 89/18, 23/20 (odluka Ustavnog suda FBiH), 44/22, 39/24", article }

/-- Labour law čl. 1, 'ako drugim zakonom … nije drugačije određeno', for the school law: in a case of its čl. 99 st. 9 another law determines
otherwise, if a special cantonal law counts. -/
def otherwiseBySchoolLaw (r : OtherLaw) : Exception Hiring :=
  { source := labourLaw "čl. 1", holds := fun h => r = .specialCantonal ∧ h.agreementCase = true }

/-- Labour law čl. 20a st. 2 (quoted above). Conditions: a public institution whose founder is a canton; an admission to employment.
Compliant: the public notice comes first. Čl. 1: gives way to another federal law on every reading, never to a bylaw. -/
def mandatoryNotice (r : OtherLaw) : Norm Hiring Notice :=
  { source := labourLaw "čl. 20a st. 2"
    scope := fun h => h.cantonalPublic = true ∧ h.newAdmission = true
    exceptions := [otherwiseBySchoolLaw r]
    yields := fun src => src.jurisdiction = .fbih ∧ src.rank = .law ∧ src.act ≠ "Zakon o radu"
    deontic := .duty fun _ notice => notice = true }

/-- A public school employs someone who had no job, in a case the agreement names. -/
def witness : Hiring := { cantonalPublic := true, newAdmission := true, agreementCase := true }

theorem notice_applies : (mandatoryNotice .federalOnly).applies witness := by
  refine ⟨⟨rfl, rfl⟩, ?_⟩
  intro e he hh
  have he' : e = otherwiseBySchoolLaw .federalOnly := by simpa [mandatoryNotice] using he
  subst he'
  exact OtherLaw.noConfusion hh.1

/-- The witness in words: a public primary school of the Canton employs a teacher who had no job, for an indefinite time and without a notice, in
a case a collective agreement names. The school law allows it; the labour law requires the notice, **if** a cantonal law is no 'drugi zakon'. -/
theorem conflict : GenuineConflict schoolLaw (mandatoryNotice .federalOnly) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, notice_applies, false, rfl, Bool.false_ne_true⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- The same admission under the rulebook, on the same reading. -/
theorem conflict_rulebook : GenuineConflict rulebook (mandatoryNotice .federalOnly) :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, notice_applies, false, rfl, Bool.false_ne_true⟩,
    unsettled_of_order_ne (fun h => Jurisdiction.noConfusion h) (fun h => h) (fun h => Jurisdiction.noConfusion h.1)⟩

/-- On the other reading the labour law gives way in every case of the agreement: neither the school law nor the rulebook collides with it. -/
theorem no_collision_if_other_law (h : Hiring) :
    ¬ Collide schoolLaw (mandatoryNotice .specialCantonal) h ∧ ¬ Collide rulebook (mandatoryNotice .specialCantonal) h :=
  ⟨fun hc => not_collide_of_defeated_right ⟨otherwiseBySchoolLaw .specialCantonal, List.mem_cons_self .., rfl, hc.1.1⟩ hc,
    fun hc => not_collide_of_defeated_right ⟨otherwiseBySchoolLaw .specialCantonal, List.mem_cons_self .., rfl, hc.1.1.2⟩ hc⟩

/-- Control: if the agreements name only cases without a new admission (a transfer), nothing collides on either reading. -/
theorem apart_without_admission (r : OtherLaw) (h : Hiring) (hn : h.newAdmission = false) :
    ¬ Collide schoolLaw (mandatoryNotice r) h ∧ ¬ Collide rulebook (mandatoryNotice r) h :=
  ⟨fun ⟨_, hb, _⟩ => Bool.noConfusion (hn.symm.trans hb.1.2), fun ⟨_, hb, _⟩ => Bool.noConfusion (hn.symm.trans hb.1.2)⟩

end BihLaw.Findings.Bih4555
