import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-3500: an employee once convicted of forging a public document as mentor of pupils in dual education: barred by the rulebook (čl. 15 st. 4, 5), open to them under the school law (čl. 45 st. 12, 13)

Formalized in MH-2473.

**The rulebook** (Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца, Službeni glasnik Republike Srpske 5/24), čl. 15 st. 4: 'Ментор или друго лице
задужено за рад са ученицима је лице које није правоснажном пресудом осуђивано, нити је против њега покренут кривични поступак за кривична дјела учињена против службене дужности, против полног
интегритета, сексуалног злостављања и искориштавања дјетета, за кривична дјела фалсификовање јавне исправе, недозвољена производња и промет опојних дрога, омогућавање уживања опојних дрога, и које се
не води у Регистру …'. St. 5: 'За рад са ученицима послодавац не може одредити лице које не испуњава услове из става 4. овог члана.'

**The school law** (Zakon o srednjem obrazovanju i vaspitanju, 41/18 to 59/26), čl. 45 st. 12: the pupil 'ima mentora, kojeg je poslodavac odredio da realizuje praktičnu nastavu'. St. 13: 'Mentor je lice
koje je u radnom odnosu kod poslodavca i ima položen ispit za mentora, koji se polaže u Privrednoj komori.' Čl. 102 st. 4 has the rulebook's list, for another place: 'Rad u školi ne može obavljati lice
koje je pravosnažnom presudom osuđivano …'.

**The criminal code** (RS Krivični zakonik, 64/17 to 78/26), čl. 86 st. 3: 'Pravne posljedice osude mogu se odrediti samo zakonom i nastupaju po sili zakona kojim su propisane.' Čl. 87 st. 2 tač. 1 counts among them
'zabrana vršenja određenih poslova ili funkcija u … privrednim društvima i u drugim pravnim licima'. Čl. 89 st. 4: after a served prison sentence 'osuđena lica i prije rehabilitacije uživaju sva prava utvrđena
ustavom, zakonima ili drugim propisima, osim onih koja su im ograničena usljed izrečene mjere bezbjednosti ili usljed nastupanja pravne posljedice osude'.

Modelling choices.
* **Is a mentor's work 'rad u školi'?** If it were, čl. 102 st. 4 would bar the same persons by law and nothing would collide (`no_collision_if_work_in_school`). Read as no: in dual education the practical training
  'odvija se u cijelosti kod poslodavca' (čl. 45 st. 2); educational work 'u školi' is done by teachers and associates (čl. 102 st. 1); čl. 102 stands in the chapter 'RADNICI ŠKOLE', and a mentor is the employer's
  worker; and where the law wants the list for someone else it repeats it (the director, čl. 129 st. 2 tač. 3). It is a reading, and the main doubt. The witness's training is wholly at the employer.
* **Is čl. 45 st. 13 complete?** The law names two conditions and lets the employer choose among those who meet them: read as a permission. If st. 13 only gave a minimum that a bylaw may add to, this pair would not collide
  (`no_collision_if_minimum`). Čl. 46 st. 5 gives the minister 'način obrazovanja', and čl. 45 st. 9 gives the conditions for training at an employer to the Chamber of Commerce; neither lets the minister bar persons. And
  the code would still ask for a law: `conflict_code` does not use st. 13 as a complete list.
* **`conflict_code`**: a ban on certain work that follows from a conviction is a legal consequence of it (čl. 87 st. 2 tač. 1), and only a law can lay one down. So the served sentence leaves the person their rights,
  the employer's choice of them included. Čl. 89 st. 4 leaves only two limits, a security measure and a legal consequence, so calling the bar a mere condition for the work does not save it, as in BIH-1792. If the code did not
  address conditions for a post at all, nothing would collide with it (`no_collision_if_code_not_addressed`).
* The witness is not in the register of offenders against children: a special law on it is not in corpus/, so a bar for those persons may have a basis in law. Pending proceedings are left out as well.
* 'Drugo lice' without the exam (rulebook čl. 15 st. 3) is not covered by čl. 45 st. 13: the witness has passed it.
* Priority: a bylaw against laws of the same legal order; neither gives way: `unsettled_of_rank_ne`. *Lex superior* names the law.
-/

namespace BihLaw.Findings.Bih3500

/-- Someone an employer wants to assign to pupils in practical training. -/
structure Person where
  /-- Employed by the employer. -/
  employed : Bool
  /-- Passed the mentor's exam at the Chamber of Commerce. -/
  exam : Bool
  /-- A final conviction for an offence of the list (the same in the law and the rulebook), not deleted. -/
  convicted : Bool
  /-- A prison sentence for it has been served, remitted or time-barred (code čl. 89 st. 4). -/
  served : Bool
  /-- A security measure of the court (a ban on an occupation) bars the work. -/
  securityMeasure : Bool
  /-- Proceedings are pending for an offence of the list. -/
  pending : Bool
  /-- In the register of persons convicted of sexual abuse and exploitation of children. -/
  inRegister : Bool
  /-- The work with the pupils is 'rad u školi' (law čl. 102 st. 4). -/
  workInSchool : Bool
  deriving Repr

/-- Conduct: whether the employer assigns the person to the pupils. -/
abbrev Assigned := Bool

def rulebookSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину образовања ученика у дуалном систему образовања и практичној настави код послодавца",
    gazette := "Službeni glasnik Republike Srpske 5/24", article }

def schoolSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Zakon o srednjem obrazovanju i vaspitanju",
    gazette := "Službeni glasnik Republike Srpske 41/18, 35/20, 92/20, 55/23, 59/26", article }

def kzSource (article : String) : Source :=
  { jurisdiction := .rs, rank := .law, act := "Krivični zakonik Republike Srpske",
    gazette := "Službeni glasnik Republike Srpske 64/17, 104/18 (Odluka Ustavnog suda), 15/21, 89/21, 73/23, 105/24 (Odluka Ustavnog suda), 19/25, 31/25, 85/25 (Odluka Ustavnog suda), 92/25, 25/26, 78/26; Službeni glasnik BiH 9/24, 36/25 (Odluke Ustavnog suda BiH); www.ohr.int – Odluka visokog predstavnika 12/23", article }

/-- Who fails rulebook čl. 15 st. 4. -/
def Listed (s : Person) : Prop := s.convicted = true ∨ s.pending = true ∨ s.inRegister = true

/-- Rulebook čl. 15 st. 4 with st. 5, quoted above. Condition: the person fails st. 4. Compliant: not assigned. -/
def bar : Norm Person Assigned :=
  { source := rulebookSource "čl. 15 st. 4, 5"
    scope := Listed
    deontic := .duty fun _ c => c = false }

/-- Law čl. 102 st. 4, quoted above: the bar the law itself has, for work in a school. -/
def schoolBar : Exception Person :=
  { source := schoolSource "čl. 102 st. 4", holds := fun s => s.workInSchool = true ∧ Listed s }

/-- A court's ban on an occupation (a security measure) stands beside every rule here. -/
def courtBan : Exception Person :=
  { source := kzSource "čl. 89 st. 4 (mjera bezbjednosti)", holds := fun s => s.securityMeasure = true }

/-- Law čl. 45 st. 12, 13, quoted above. Conditions: employed by the employer, mentor's exam passed. Allowed: the employer assigns the person. -/
def employerMayChoose : Norm Person Assigned :=
  { source := schoolSource "čl. 45 st. 12, 13"
    scope := fun s => s.employed = true ∧ s.exam = true
    exceptions := [schoolBar, courtBan]
    deontic := .permission fun _ c => c = true }

/-- Code čl. 89 st. 4 with čl. 86 st. 3 and 87 st. 2 tač. 1, quoted above. Conditions: a convicted person who has served the sentence, and otherwise fit for the work under the law (employed, exam). Exceptions: a consequence of
the conviction laid down by a law, and a security measure. Allowed: the person is assigned like anyone else. The register and pending proceedings are other grounds and are not covered. -/
def rightsAfterSentence : Norm Person Assigned :=
  { source := kzSource "čl. 89 st. 4, čl. 86 st. 3"
    scope := fun s => s.convicted = true ∧ s.served = true ∧ s.pending = false ∧ s.inRegister = false ∧ s.employed = true ∧ s.exam = true
    exceptions := [schoolBar, courtBan]
    deontic := .permission fun _ c => c = true }

/-- Witness: a skilled joiner employed by a furniture maker, mentor's exam passed, sentenced to eight months of prison for forging a public document and released a year ago, so
the conviction is not yet deleted (čl. 90 st. 2 tač. 3: three years). The training is wholly at the employer. -/
def witness : Person :=
  { employed := true, exam := true, convicted := true, served := true, securityMeasure := false, pending := false, inRegister := false, workInSchool := false }

theorem no_exception_holds {e : Exception Person} (he : e ∈ [schoolBar, courtBan]) : ¬ e.holds witness := by
  simp only [List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact fun h => Bool.noConfusion h.1
  · exact fun h => Bool.noConfusion h

theorem bar_applies : bar.applies witness := Norm.applies_of_no_exceptions rfl (Or.inl rfl)

/-- The witness in words: a furniture maker wants to make a skilled joiner the mentor of a pupil. The joiner works there and has passed the mentor's exam, which is all the law asks; a year ago they finished a prison
sentence for forging a public document. The rulebook forbids the employer to assign them. -/
theorem conflict : GenuineConflict employerMayChoose bar :=
  ⟨witness, ⟨⟨⟨rfl, rfl⟩, fun _ he => no_exception_holds he⟩, bar_applies, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The same witness against the criminal code: no law lays this consequence down. -/
theorem conflict_code : GenuineConflict rightsAfterSentence bar :=
  ⟨witness, ⟨⟨⟨rfl, rfl, rfl, rfl, rfl, rfl⟩, fun _ he => no_exception_holds he⟩, bar_applies, true, rfl, fun h => Bool.noConfusion h⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) (fun h => h) (fun h => h)⟩

/-- The law is the higher norm. That says which norm to apply and does not cure the rulebook. -/
theorem law_superior : PrevailsBy .superior employerMayChoose bar :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-! ## Controls -/

/-- If the mentor's work is 'rad u školi', the law bars the same persons itself. -/
theorem no_collision_if_work_in_school (s : Person) (h : s.workInSchool = true) :
    ¬ Collide employerMayChoose bar s ∧ ¬ Collide rightsAfterSentence bar s :=
  ⟨fun hc => hc.1.2 schoolBar (List.mem_cons_self ..) ⟨h, hc.2.1.1⟩, fun hc => hc.1.2 schoolBar (List.mem_cons_self ..) ⟨h, hc.2.1.1⟩⟩

/-- Čl. 45 st. 13 if it were a minimum to which the minister's rulebook may add. -/
def employerMayChooseMinimum : Norm Person Assigned :=
  { employerMayChoose with exceptions := [{ source := schoolSource "čl. 46 st. 5", holds := Listed }] }

theorem no_collision_if_minimum (s : Person) : ¬ Collide employerMayChooseMinimum bar s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- The code if it did not address the conditions for a post. -/
def rightsAfterSentenceUnlessPost : Norm Person Assigned :=
  { rightsAfterSentence with exceptions := [{ source := rulebookSource "čl. 15 st. 4", holds := Listed }] }

theorem no_collision_if_code_not_addressed (s : Person) : ¬ Collide rightsAfterSentenceUnlessPost bar s :=
  fun h => h.1.2 _ (List.mem_singleton.2 rfl) h.2.1.1

/-- A person with a clean record: the rulebook asks nothing. -/
theorem no_collision_clean_record (s : Person) (h : ¬ Listed s) : ¬ Collide employerMayChoose bar s :=
  fun hc => h hc.2.1.1

end BihLaw.Findings.Bih3500
