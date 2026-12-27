import BihLaw.Defeasible

/-!
# BIH-3848, blind cross-check (MH-2596)

Independent second formalization, from the claim and the corpus text only. The telephone or computer of a suspect is searched, and the
official asks the suspect how to use it (the code that unlocks it). One article obliges whoever uses the device to give the
information needed; another says that a suspect need not answer questions. The person whose conduct is judged is the user of the device.
-/

namespace BihLaw.Findings.Bih3848CrossCheck

/-- The law on criminal procedure, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law
    act := "Zakon o krivičnom postupku Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 3/03, 32/03 (ispr.), 36/03, 26/04, 63/04, 13/05, 48/05, 46/06, 76/06, 29/07, 32/07, 53/07, 76/07, 15/08, 58/08, 12/09, 16/09, 93/09, 72/13, 65/18"
    article }

/-- The person's place in the proceedings. Suspect: grounds for suspicion that the person committed an offence; accused: a count of the
indictment is confirmed (čl. 20). -/
inductive Role where
  | suspect | accused | otherPerson
  deriving DecidableEq

/-- What a question put to the person is about. -/
inductive Question where
  /-- how to use the device: a code, a password, where the data are kept -/
  | useOfDevice
  /-- the offence, the defence, or anything else -/
  | otherMatter
  deriving DecidableEq

structure Situation where
  /-- sufficient grounds to suspect that the perpetrator, an accomplice, traces of the offence or objects important for the
  proceedings will be found (čl. 51 st. 1) -/
  sufficientGrounds : Bool
  /-- the search is ordered by the court, or allowed without an order (čl. 53, 64) -/
  authorised : Bool
  /-- the thing searched is a computer system, a device for storing computer and electronic data or a mobile telephone (čl. 51 st. 2) -/
  deviceSearched : Bool
  /-- the person uses that device ('koja se koriste ovim uređajima') -/
  usesDevice : Bool
  /-- using the device takes information from its user ('potrebna obavještenja'), such as a code that is not known -/
  informationNeeded : Bool
  role : Role
  /-- the question put to the person, if any -/
  question : Option Question

/-- What the person does. -/
structure Conduct where
  enablesAccess : Bool
  handsOverMedium : Bool
  /-- tells the officials what they need to know to use the device -/
  givesInformation : Bool
  /-- answers a question on another matter -/
  answersOtherMatter : Bool

/-- Whether the conduct answers the question put: telling how the device is used is the answer to a question about just that. -/
def answers (s : Situation) (c : Conduct) : Prop :=
  match s.question with
  | some .useOfDevice => c.givesInformation = true
  | some .otherMatter => c.answersOtherMatter = true
  | none => False

/-- The person is a suspect or an accused. -/
def defendant (s : Situation) : Prop := s.role = .suspect ∨ s.role = .accused

/-- Čl. 51 st. 1: 'Pretresanje stana i ostalih prostorija osumnjičenog, odnosno optuženog i drugih osoba, kao i njihovih pokretnih stvari
izvan stana može se poduzeti samo onda ako ima dovoljno osnova za sumnju da se kod njih nalaze učinitelj, saučesnik, tragovi krivičnog
djela ili predmeti važni za postupak.'
St. 2: 'Pretresanje pokretnih stvari, u smislu odredbe stava (1) ovog člana, obuhvata i pretresanje kompjuterskih sistema, uređaja za
pohranjivanje kompjuterskih i elektronskih podataka, kao i mobilnih telefonskih aparata. Lica koja se koriste ovim uređajima dužna su
omogućiti pristup, predati medij na kojem su pohranjeni podaci, te pružiti potrebna obavještenja za upotrebu tih uređaja. Lice koje odbije
njihovu predaju može se kazniti prema odredbi člana 65. stav (5) ovog zakona.'
Every user of the device is bound, and st. 1 names the suspect and the accused first among those whose things are searched. -/
def mustInform : Norm Situation Conduct where
  source := law "čl. 51 st. 2, čl. 51 st. 1"
  scope s := s.sufficientGrounds = true ∧ s.authorised = true ∧ s.deviceSearched = true ∧ s.usesDevice = true
  deontic := .duty fun s c =>
    c.enablesAccess = true ∧ c.handsOverMedium = true ∧ (s.informationNeeded = true → c.givesInformation = true)

/-- Čl. 6 st. 3: 'Osumnjičeni, odnosno optuženi nije dužan iznijeti svoju odbranu niti odgovarati na postavljena pitanja.'
No stage, no person asking and no subject of the question is named, so a question on the device is one of them. Not being bound to
answer is read as leave to be silent. -/
def maySilent : Norm Situation Conduct where
  source := law "čl. 6 st. 3"
  scope s := defendant s ∧ s.question ≠ none
  deontic := .permission fun s c => ¬ answers s c

/-- The court orders a search of a suspect's telephone. It is locked, and the official asks the suspect for the code. -/
def witness : Situation :=
  { sufficientGrounds := true, authorised := true, deviceSearched := true, usesDevice := true
    informationNeeded := true, role := .suspect, question := some .useOfDevice }

/-- The suspect hands the telephone over, puts nothing in the way of access, and does not tell the code. -/
def silent : Conduct :=
  { enablesAccess := true, handsOverMedium := true, givesInformation := false, answersOtherMatter := false }

/-- A question to the suspect without any search. -/
def questioningOnly : Situation :=
  { witness with sufficientGrounds := false, authorised := false, deviceSearched := false, question := some .otherMatter }

/-- The same search where the user of the telephone is not a suspect. -/
def otherUser : Situation := { witness with role := .otherPerson }

/-- The conditions cross, both paragraphs stand in one act, and no clause orders them. -/
theorem unsettled : ¬ Settled maySilent mustInform ∧ ¬ Settled mustInform maySilent :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := questioningOnly) (by simp [maySilent, defendant, questioningOnly, witness])
      (by simp [mustInform, questioningOnly]))
    (not_moreSpecific_of (t := otherUser) (by simp [mustInform, otherUser, witness])
      (by simp [maySilent, defendant, otherUser]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

theorem witness_silent : maySilent.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [maySilent, defendant, witness])

theorem witness_inform : mustInform.applies witness :=
  Norm.applies_of_no_exceptions rfl (by simp [mustInform, witness])

/-- The suspect of the witness uses the telephone that is lawfully searched, so must give the code; as a suspect who is asked for it, the
same person need not answer. Silence about the code is allowed by the one paragraph and a breach of the other. -/
theorem conflict : GenuineConflict maySilent mustInform :=
  ⟨witness, ⟨witness_silent, witness_inform,
    silent, by simp [answers, witness, silent], by simp [witness, silent]⟩, unsettled⟩

/-- Control: where no information is needed, a silent suspect can meet the whole duty; handing over the device is no answer. -/
theorem silent_complies_if_not_needed (s : Situation) (h : s.informationNeeded = false) :
    silent.enablesAccess = true ∧ silent.handsOverMedium = true ∧
      (s.informationNeeded = true → silent.givesInformation = true) := by
  simp [silent, h]

/-! ## The other readings -/

/-- Čl. 6 st. 3 read for questions on the charge only: how a device is used would be no 'question put' in its sense. -/
def maySilentOnCharge : Norm Situation Conduct :=
  { maySilent with scope := fun s => defendant s ∧ s.question = some .otherMatter }

/-- Control: on that reading the witness falls under the duty alone. The paragraph names defence and questions separately ('niti'). -/
theorem no_collision_if_charge_only : ¬ Collide maySilentOnCharge mustInform witness := by
  intro h
  have := h.1.1.2
  simp [witness] at this

/-- Čl. 65 st. 9: 'Mjere iz st. 5. i 6. ovog člana ne mogu se primijeniti prema osumnjičenom, odnosno optuženom niti osobama koje su
oslobođene dužnosti svjedočenja.'
Read as taking the suspect and the accused out of the duty itself. -/
def mustInformOthers : Norm Situation Conduct :=
  { mustInform with exceptions := [{ source := law "čl. 65 st. 9", holds := defendant }] }

/-- Control: on that reading nothing collides. The words take away the measures (fine and prison), not the duty, so `conflict` does not
use it: a duty without a sanction is still a duty. -/
theorem no_conflict_if_exempt : ¬ GenuineConflict maySilent mustInformOthers := by
  intro ⟨s, h, _⟩
  exact h.2.1.2 _ (List.mem_singleton.mpr rfl) h.1.1.1

/-- The duty looked at only as it meets a questioned suspect. -/
def mustInformDefendant : Norm Situation Conduct :=
  { mustInform with scope := fun s => mustInform.scope s ∧ maySilent.scope s }

/-- Control: cut down to that case the duty would be the special rule and prevail. The article speaks of all who use the device, so the
cut is not its own. -/
theorem settled_if_cut_down : Settled mustInformDefendant maySilent :=
  settled_specialis_within_act rfl rfl rfl
    ⟨fun _ h => h.2, questioningOnly, by simp [maySilent, defendant, questioningOnly, witness],
      by simp [mustInformDefendant, mustInform, questioningOnly]⟩
    (fun _ h => h) (fun _ h => h) (fun _ h => h)

end BihLaw.Findings.Bih3848CrossCheck
