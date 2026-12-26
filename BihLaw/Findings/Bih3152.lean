import BihLaw.Defeasible

/-!
# BIH-3152: language certificate from a faculty or a secondary school: proves knowledge of the language (state evidence rulebook 7/14 čl. 3 tač. a) vs only from an institution that teaches under the adult education rules (RS evidence rulebook 86/14 čl. 3 st. 1 tač. 1)

Formalized in MH-2175. Pravilnik o preciziranju dokaza … (Službeni glasnik BiH 7/14); Правилник о начину прибављања доказа … (Službeni glasnik Republike
Srpske 86/14).

* State čl. 3 tač. a: 'potvrdom o položenom ispitu iz poznavanja pisma i jezika jednog od konstituirajućih naroda u BiH na fakultetu, srednjoškolskoj ustanovi
  ili ustanovi za obrazovanje odraslih koje su ovlaštene od strane ministarstva nadležnog za obrazovanje da izvode programe iz službenih jezika BiH'.
* RS čl. 3 st. 1: the knowledge 'доказује се: 1) потврдом о положеном испиту … издатом од акредитоване установе која, у складу са прописима којима се регулише
  област образовања одраслих, изводи обуку из језика и писма …, 2) свједочанством о завршеном основном образовању, те дипломом о завршеном средњем или високом
  образовању у Босни и Херцеговини, 3) свједочанством иностране образовне установе … или свједочанством о завршеном курсу најмање Б1 степена знања'.
* Both free citizens of Serbia, Croatia and Montenegro from the proof (state čl. 3 tač. d, RS čl. 3 st. 2).

**One procedure, both rulebooks.** The RS ministry decides on the citizenship of BiH by the state conditions (state law čl. 31 st. 2, čl. 9; čl. 49 has the
Ministry of Civil Affairs specify the proofs) and with it on that of Republika Srpska: the application and the guarantee are for both (RS law čl. 11 st. 1
tač. k; RS rulebook Prilog 1), and one citizenship is not had without the other (RS law čl. 2). Were each rulebook to govern its own citizenship
only, both could be obeyed on paper, by holding the same knowledge of the same language proved for one citizenship and unproved for the other
(`apart_if_each_governs_its_own_citizenship`, `only_by_two_answers`). That reading is not taken.

**They collide.** The state rulebook names three kinds of institution, so the faculty and the school count as such, without being institutions for adult
education. The RS list is closed: three numbered proofs after 'доказује се', without 'и друго'. A certificate of an examination at a faculty that does not
teach under the adult education rules is none of them.

**Where they do not.** A faculty or school that also teaches adults under those rules (RS law on adult education čl. 13 st. 1, 2) meets both
(`no_collision_if_under_adult_rules`), and so does an applicant who has a proof of RS tač. 2 or 3, as a certificate of a finished B1 course.

**Priority.** Bylaws of two legal orders, neither giving way in its text: nothing settles the pair. State law čl. 1 st. 2 asks entity laws to agree with it; it
does not name bylaws and orders nothing here.

Conduct: whether the ministry accepts the knowledge of the language as proved.
-/

namespace BihLaw.Findings.Bih3152

open BihLaw

inductive Institution where
  | faculty
  | secondarySchool
  | adultEducation
  | other
  deriving DecidableEq, Repr

/-- An application with a certificate of a passed examination in the language. -/
structure Application where
  /-- the applicant is a citizen of Serbia, Croatia or Montenegro -/
  exemptNational : Bool
  issuedBy : Institution
  /-- the ministry competent for education authorised the institution to teach the official languages -/
  authorised : Bool
  /-- the institution is accredited and teaches the language under the rules on adult education -/
  underAdultRules : Bool
  /-- a proof of RS čl. 3 st. 1 tač. 2 or 3 is in the file too (schooling, a finished B1 course) -/
  otherRsProof : Bool
  deriving DecidableEq, Repr

def stateRulebook (article : String) : Source :=
  { jurisdiction := .state, rank := .bylaw,
    act := "Pravilnik o preciziranju dokaza o ispunjavanju uvjeta za sticanje državljanstva Bosne i Hercegovine naturalizacijom i olakšanom naturalizacijom",
    gazette := "Službeni glasnik BiH 7/14", article }

def rsRulebook (article : String) : Source :=
  { jurisdiction := .rs, rank := .bylaw,
    act := "Правилник о начину прибављања доказа у поступку за стицање држављанства Републике Српске прирођењем и олакшаним прирођењем",
    gazette := "Službeni glasnik Republike Srpske 86/14", article }

/-- State čl. 3 tač. a: the issuers it names, authorised. -/
def StateProof (s : Application) : Prop :=
  (s.issuedBy = .faculty ∨ s.issuedBy = .secondarySchool ∨ s.issuedBy = .adultEducation) ∧ s.authorised = true

/-- RS čl. 3 st. 1: tač. 1, or tač. 2 or 3. -/
def RsProof (s : Application) : Prop := s.underAdultRules = true ∨ s.otherRsProof = true

/-- State čl. 3 tač. a (quoted above). Conditions encoded: a certificate of an authorised faculty, secondary school or institution for adult education;
exception: the citizens of tač. d. Allowed: the ministry accepts the knowledge as proved. -/
def certificateProves : Norm Application Bool :=
  { source := stateRulebook "čl. 3 tač. a"
    enacted := 20140129
    scope := StateProof
    exceptions := [{ source := stateRulebook "čl. 3 tač. d", holds := fun s => s.exemptNational = true }]
    deontic := .permission fun _ accepts => accepts = true }

/-- RS čl. 3 st. 1 (quoted above). Condition encoded: the knowledge is to be proved; exception: the citizens of st. 2. Compliant: it is accepted only on a
proof of the list. -/
def onlyListedProof : Norm Application Bool :=
  { source := rsRulebook "čl. 3 st. 1 tač. 1"
    enacted := 20141007
    scope := fun _ => True
    exceptions := [{ source := rsRulebook "čl. 3 st. 2", holds := fun s => s.exemptNational = true }]
    deontic := .duty fun s accepts => accepts = true → RsProof s }

/-- A Chinese citizen with permanent residence in Banja Luka passed the examination at an authorised faculty that does not teach under the adult education rules,
and has neither schooling in the language nor a B1 course. -/
def witness : Application := ⟨false, .faculty, true, false, false⟩

theorem certificate_applies : certificateProves.applies witness := by
  refine ⟨⟨Or.inl rfl, rfl⟩, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

theorem list_applies : onlyListedProof.applies witness := by
  refine ⟨trivial, fun e he hh => ?_⟩
  cases he with
  | head => exact Bool.noConfusion hh
  | tail _ h => cases h

/-- `witness`: by the state rulebook the ministry may accept the certificate of the faculty; by the RS rulebook it may not. -/
theorem conflict : GenuineConflict certificateProves onlyListedProof :=
  ⟨witness,
    ⟨certificate_applies, list_applies, true, rfl, fun h => by rcases h rfl with h | h <;> cases h⟩,
    unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)⟩

/-- Control: an institution that teaches under the adult education rules meets both. -/
theorem no_collision_if_under_adult_rules (s : Application) (h : s.underAdultRules = true) :
    ¬ Collide certificateProves onlyListedProof s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inl h

/-- Control: so does an applicant with another proof of the RS list. -/
theorem no_collision_with_other_proof (s : Application) (h : s.otherRsProof = true) :
    ¬ Collide certificateProves onlyListedProof s :=
  fun ⟨_, _, _, _, hn⟩ => hn fun _ => Or.inr h

/-- The answer to the same condition, given apart for each citizenship. -/
structure TwoAnswers where
  forBiH : Bool
  forRS : Bool
  deriving DecidableEq, Repr

/-- The reading not taken: the state rulebook speaks of the citizenship of BiH only, here even as a duty to accept. -/
def certificateProvesForBiH : Norm Application TwoAnswers :=
  { source := certificateProves.source, enacted := certificateProves.enacted, scope := certificateProves.scope
    exceptions := certificateProves.exceptions
    deontic := .duty fun _ c => c.forBiH = true }

/-- The reading not taken: the RS rulebook speaks of the citizenship of Republika Srpska only. -/
def onlyListedProofForRS : Norm Application TwoAnswers :=
  { source := onlyListedProof.source, enacted := onlyListedProof.enacted, scope := onlyListedProof.scope
    exceptions := onlyListedProof.exceptions
    deontic := .duty fun s c => c.forRS = true → RsProof s }

theorem apart_if_each_governs_its_own_citizenship (s : Application) : ¬ Collide certificateProvesForBiH onlyListedProofForRS s :=
  fun ⟨_, _, h⟩ => h ⟨true, false⟩ ⟨rfl, fun h => Bool.noConfusion h⟩

/-- In `witness` that takes two opposite answers to one question. -/
theorem only_by_two_answers (c : TwoAnswers) (hb : c.forBiH = true) (hr : c.forRS = true → RsProof witness) : c.forBiH ≠ c.forRS := by
  intro h
  rcases hr (h.symm.trans hb) with h | h <;> cases h

end BihLaw.Findings.Bih3152
