import BihLaw.Findings.Bih1792

/-!
# BIH-2657: a school worker or head in Kanton Sarajevo convicted of an offence punishable by six (head: three) months of prison must lose the employment or mandate (Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi čl. 105 st. 4, čl. 109 st. 14) vs no legal consequence can follow a fine or a suspended sentence (FBiH Krivični zakon čl. 117 st. 2, čl. 118 st. 1 tač. a, b)

Formalized in MH-1934. This module also holds what BIH-2658 to BIH-2661 share: the situation type, the federal duty, the shape of the cantonal
loss, the general theorem and the readings not taken. Sanctions and deletion of a conviction are those of BIH-1792.

**The federal law** ("KZ"): Krivični zakon Federacije Bosne i Hercegovine, 36/03 with its amendments to 58/25 (applied in `corpus/`; no official
consolidation), in force 1. 8. 2003.
* čl. 117 st. 1: 'Osude za određena krivična djela mogu imati za pravnu posljedicu prestanak ili gubitak određenih prava …' St. 2: 'Pravne posljedice
  osude ne mogu nastupiti kad je za krivično djelo učinitelju izrečena novčana kazna, sudska opomena ili uvjetna osuda ili kad je učinitelj oslobođen
  kazne.' St. 3: 'Pravne posljedice osude mogu se propisati samo zakonom i nastupaju po sili zakona kojim su propisane.'
* čl. 118 st. 1: 'Pravne posljedice osude koje se odnose na prestanak ili gubitak određenih prava jesu: a) prestanak vršenja određenih poslova ili
  funkcija u organima vlasti, trgovačkim društvima ili u drugim pravnim osobama; b) prestanak zaposlenja ili prestanak vršenja određenog zvanja, poziva
  ili zanimanja; c) oduzimanje dozvola ili odobrenja koja se izdaju odlukom organa vlasti …'
* čl. 2 st. 18: 'ustanova' is a 'pravna osoba' in the sense of KZ. A school or preschool institution is one.
* čl. 14 st. 2: for children over 14 and younger adults 'osim ako posebnim zakonom nije drukčije propisano'.

**The cantonal law.** Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo, Službene novine Kantona Sarajevo 27/24
(11. 7. 2024), in force on the eighth day after publication, 19. 7. 2024, applied from the school year 2024/25 (čl. 141).
* čl. 105 st. 3: 'U slučaju kada je protiv lica iz stava (1) ovog člana [holders of functions in the school's bodies and school workers] potvrđena
  optužnica za krivična djela za koja se odredbama Krivičnog zakona Federacije … može izreći kazna zatvora u trajanju od šest mjeseci i više, škola je
  obavezna donijeti odluku o suspenziji …' St. 4: 'Licima iz stava (3) ovog člana kojima je izrečena pravosnažna presuda ili mjera zbog počinjenog
  jednog ili više krivičnih djela iz stava (3) ovog člana škola je obavezna donijeti rješenje o prestanku radnog odnosa …'
* čl. 109 st. 14: 'Školski odbor obavezan je razriješiti dužnosti direktora i prije isteka mandata … u slučaju nastupanja okolnosti iz st. (8), (9) i
  (10) ovog člana.' St. 10: a person 'protiv kojeg je potvrđena optužnica ili izrečena pravosnažna presuda ili mjera za jedno ili više krivičnih djela
  za koja se odredbama Krivičnog zakona Federacije Bosne i Hercegovine može izreći kazna zatvora u trajanju od tri mjeseca i više'. Only the final
  judgment is claimed: the dismissal after an indictment alone follows no conviction, and KZ čl. 117 does not speak of it.

**The questions, decided here for the group.**
1. *Is a measure the school or board 'je obavezna' to take a legal consequence that arises 'po sili zakona'? Yes.* (a) KZ defines the term by content,
   and čl. 118 st. 1 tač. a and b name these very losses. (b) The same list has the 'oduzimanje' of a licence (tač. c), which some body has to carry out,
   so an implementing act does not take a measure out of the list. (c) The cantonal law itself attaches the loss to the conviction and leaves the
   body nothing to weigh; the ruling only carries it out. 'Po sili zakona' (st. 3) sets apart a consequence laid down by a law from one a court imposes.
   (d) St. 3 says how a consequence arises; were it read as a definition, a law could escape st. 2 by ordering a body to do what it may not do itself.
   A provision that the body 'može' dismiss is another matter. This is an inference, no express clause; on the other reading nothing collides
   (`no_conflict_if_not_consequence`).
2. *Deletion*: the duty is modelled only while the conviction is not deleted (čl. 125 st. 7), in favour of no conflict.
3. *Cantonal laws*: as in BIH-1792, čl. 117 st. 3 addresses whatever law lays a consequence down. Otherwise nothing collides
   (`no_conflict_if_not_addressed`).

Modelling choices.
* 'može izreći kazna zatvora u trajanju od N mjeseci i više': the longest prison sentence laid down for the offence is at least N months. The rule looks
  at the punishment the offence may bring, not at the one imposed.
* 'pravosnažna presuda ili mjera zbog počinjenog … krivičnog djela': a judgment that finds the offence committed (no acquittal), with any sanction
  imposed; 'mjera' takes in the KZ's 'mjere upozorenja' (čl. 59: court admonition, suspended sentence). A remitted punishment, where nothing is
  imposed, is left out, in favour of no conflict.
* Conduct: whether the employment or the mandate is ended *because of the conviction*; ending it on another ground (`onOtherGround`: a disciplinary
  measure, a security measure of the court) breaks no KZ duty and is not at issue.
* Convictions under the codes of BiH, RS and Brčko are outside the situation type.
* After prison KZ allows the loss and nothing collides (`no_collision_after_prison`).

**Priority.** Two legal orders: neither the special nor the later law prevails, and no clause of either yields.
-/

namespace BihLaw.Findings.Bih2657

open BihLaw Bih1792

/-- A person working in a school or preschool institution, convicted by a final judgment under the KZ. -/
structure Person where
  /-- In an employment relationship with the school. -/
  employed : Bool
  /-- Head ('direktor') with a mandate still running. -/
  headInOffice : Bool
  /-- The indictment for the offence was confirmed ('potvrđena optužnica'). -/
  indictmentConfirmed : Bool
  /-- The longest prison sentence laid down for the offence, in months; 0 if none is. -/
  maxPrisonMonths : Nat
  /-- The conviction: the sanction and what decides on its deletion (KZ čl. 125). The fields of `Case` about a post sought play no part. -/
  conviction : Case
  /-- A child over 14 or a younger adult for whom a special law provides otherwise (KZ čl. 14 st. 2). -/
  specialLawForYoung : Bool
  deriving Repr

/-- What the school or its board does. -/
structure Measure where
  /-- The employment is ended because of the conviction. -/
  employmentEnded : Bool
  /-- The head's mandate is ended because of the conviction. -/
  mandateEnded : Bool
  /-- Employment or mandate is ended on another ground. -/
  onOtherGround : Bool
  deriving Repr, DecidableEq

/-! ## The federal duty -/

/-- KZ čl. 14 st. 2: 'osim ako posebnim zakonom nije drukčije propisano'. -/
def young : Exception Person :=
  { source := federalSource "čl. 14 st. 2", holds := fun p => p.specialLawForYoung = true }

/-- KZ čl. 117 st. 2 with čl. 118 st. 1 tač. a and b (quoted above), under a reading of the common questions. Conditions: a fine, a court admonition, a
suspended sentence or a remitted punishment; an employment or a function in a legal person. Exception: čl. 14 st. 2. Compliant: neither is ended
because of the conviction. -/
def federalUnder (r : Reading) : Norm Person Measure :=
  { source := federalSource "čl. 117 st. 2"
    enacted := 20030801
    scope := fun p => r.addressesCantons = true ∧ r.isConsequence = true ∧ p.conviction.sanction.NoConsequence ∧
      (p.employed = true ∨ p.headInOffice = true)
    exceptions := [young]
    deontic := .duty fun _ m => m.employmentEnded = false ∧ m.mandateEnded = false }

def federal : Norm Person Measure := federalUnder taken

/-! ## The shape of the cantonal loss -/

/-- 'izrečena pravosnažna presuda ili mjera': any sanction imposed; not a remitted punishment. -/
def Imposed (s : Sanction) : Prop := s ≠ .remitted

/-- A loss after a conviction. Conditions: the person is one of `who`; the offence can bring at least `months` of prison; a sanction was imposed by a final
judgment; the conviction is not deleted. Compliant: `what`. -/
def loss (src : Source) (inForce : Nat) (who : Person → Prop) (months : Nat) (what : Measure → Prop) : Norm Person Measure :=
  { source := src
    enacted := inForce
    scope := fun p => who p ∧ months ≤ p.maxPrisonMonths ∧ Imposed p.conviction.sanction ∧ ¬ p.conviction.Deleted
    deontic := .duty fun _ m => what m }

/-- Someone in employment against whom the indictment was confirmed. -/
def IndictedWorker (p : Person) : Prop := p.employed = true ∧ p.indictmentConfirmed = true

def Head (p : Person) : Prop := p.headInOffice = true

def EndsEmployment (m : Measure) : Prop := m.employmentEnded = true

def EndsMandate (m : Measure) : Prop := m.mandateEnded = true

/-- Every person such a loss reaches after a fine, a suspended sentence or an admonition is a case of the conflict. -/
theorem genuineAt {src : Source} {inForce : Nat} {who : Person → Prop} {months : Nat} {what : Measure → Prop} (canton : String)
    (hj : src.jurisdiction = .canton canton) (hwhat : ∀ m, what m → EndsEmployment m ∨ EndsMandate m) (p : Person) (hw : who p)
    (hpost : p.employed = true ∨ p.headInOffice = true) (hm : months ≤ p.maxPrisonMonths) (hs : p.conviction.sanction.NoConsequence)
    (hr : Imposed p.conviction.sanction) (hd : ¬ p.conviction.Deleted) (hy : p.specialLawForYoung = false) :
    GenuineConflictAt federal (loss src inForce who months what) p := by
  refine ⟨⟨⟨⟨rfl, rfl, hs, hpost⟩, ?_⟩, Norm.applies_of_no_exceptions rfl ⟨hw, hm, hr, hd⟩, ?_⟩,
    unsettled_of_order_ne (by show Jurisdiction.fbih ≠ src.jurisdiction; rw [hj]; exact Jurisdiction.noConfusion) id id⟩
  · intro e he
    simp only [federal, federalUnder, List.mem_cons, List.not_mem_nil, or_false] at he
    subst he
    exact fun h => Bool.false_ne_true (hy.symm.trans h)
  · intro m h
    have h1 : m.employmentEnded = false ∧ m.mandateEnded = false := h.1
    rcases hwhat m h.2 with h2 | h2
    · exact Bool.false_ne_true (h1.1.symm.trans h2)
    · exact Bool.false_ne_true (h1.2.symm.trans h2)

/-! ## Witnesses -/

/-- An adult convicted of theft (KZ čl. 286 st. 1: 'novčanom kaznom ili kaznom zatvora do tri godine', so 36 months), the judgment just final: the fine not yet
paid, or the probation still running. -/
def convictedOfTheft (head : Bool) (s : Sanction) : Person :=
  { employed := true, headInOffice := head, indictmentConfirmed := true, maxPrisonMonths := 36, specialLawForYoung := false
    conviction := { post := if head then .schoolHead else .schoolEmployee, sanction := s, monthsSince := none, deletionBlocked := false,
                    deletedByCourt := false, consequenceEndedByCourt := false, securityMeasure := false, eligible := true } }

/-- No period for deletion has begun. -/
theorem convictedOfTheft_not_deleted (head : Bool) (s : Sanction) : ¬ (convictedOfTheft head s).conviction.Deleted :=
  fun ⟨_, _, ht, _⟩ => Option.noConfusion ht

/-- A worker fined, or given a suspended sentence, for theft against a duty to end the employment. -/
theorem worker_genuineAt {src : Source} {inForce months : Nat} (canton : String) (hj : src.jurisdiction = .canton canton)
    (hm : months ≤ 36) (s : Sanction) (hs : s.NoConsequence) (hr : Imposed s) :
    GenuineConflictAt federal (loss src inForce IndictedWorker months EndsEmployment) (convictedOfTheft false s) :=
  genuineAt canton hj (fun _ h => .inl h) _ ⟨rfl, rfl⟩ (.inl rfl) hm hs hr (convictedOfTheft_not_deleted _ _) rfl

/-- A head fined, or given a suspended sentence, for theft against a duty to end the mandate. -/
theorem head_genuineAt {src : Source} {inForce months : Nat} (canton : String) (hj : src.jurisdiction = .canton canton)
    (hm : months ≤ 36) (s : Sanction) (hs : s.NoConsequence) (hr : Imposed s) :
    GenuineConflictAt federal (loss src inForce Head months EndsMandate) (convictedOfTheft true s) :=
  genuineAt canton hj (fun _ h => .inr h) _ rfl (.inl rfl) hm hs hr (convictedOfTheft_not_deleted _ _) rfl

/-! ## Where nothing collides, and the readings not taken -/

/-- After prison KZ čl. 117 st. 2 does not speak, and no norm collides with it. -/
theorem no_collision_after_prison (n : Norm Person Measure) {p : Person} (hp : p.conviction.sanction.IsPrison) : ¬ Collide federal n p := by
  rintro ⟨hf, _⟩
  have h1 : p.conviction.sanction.NoConsequence := hf.1.2.2.1
  cases hs : p.conviction.sanction <;> simp_all [Sanction.NoConsequence, Sanction.IsPrison]

/-- If a measure the school or board has to take were no legal consequence of the conviction, nothing would collide. -/
theorem no_conflict_if_not_consequence (b : Bool) (n : Norm Person Measure) : ¬ GenuineConflict (federalUnder ⟨false, b⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.2.1

/-- If the general part did not address cantonal laws, nothing would collide. -/
theorem no_conflict_if_not_addressed (b : Bool) (n : Norm Person Measure) : ¬ GenuineConflict (federalUnder ⟨b, false⟩) n :=
  fun ⟨_, h, _⟩ => Bool.false_ne_true h.1.1.1

/-! ## Kanton Sarajevo -/

def cantonalSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o odgoju i obrazovanju u osnovnoj i srednjoj školi u Kantonu Sarajevo",
    gazette := "Službene novine Kantona Sarajevo 27/24", article := article }

/-- KS čl. 105 st. 4 with st. 3 and 1 (quoted above). Conditions: a school worker (or holder of a function employed there) with a confirmed indictment; an
offence that can bring six months of prison or more; a final judgment or measure. Compliant: the employment is ended. -/
def worker : Norm Person Measure := loss (cantonalSource "čl. 105 st. 4") 20240719 IndictedWorker 6 EndsEmployment

/-- KS čl. 109 st. 14 with st. 10 (quoted above). Conditions: head in office; an offence that can bring three months of prison or more; a final judgment or
measure. Compliant: the mandate is ended. -/
def head : Norm Person Measure := loss (cantonalSource "čl. 109 st. 14") 20240719 Head 3 EndsMandate

/-- The witness in words: a teacher, an adult, is fined for theft by a judgment that has just become final. The offence can bring three years of prison, so
čl. 105 st. 4 orders the school to end the employment; KZ čl. 117 st. 2 with čl. 118 st. 1 tač. b lets no such consequence follow a fine. -/
theorem conflict : GenuineConflict federal worker :=
  ⟨_, worker_genuineAt "Sarajevo" rfl (by decide) .fine trivial (by simp [Imposed])⟩

/-- The same teacher with a suspended sentence (KZ čl. 62 st. 3: up to two years of prison fixed). -/
theorem conflict_suspended : GenuineConflict federal worker :=
  ⟨_, worker_genuineAt "Sarajevo" rfl (by decide) .suspended trivial (by simp [Imposed])⟩

/-- A head fined for theft: the board must dismiss them under čl. 109 st. 14; KZ čl. 118 st. 1 tač. a and čl. 117 st. 2 exclude it. -/
theorem conflict_head : GenuineConflict federal head :=
  ⟨_, head_genuineAt "Sarajevo" rfl (by decide) .fine trivial (by simp [Imposed])⟩

end BihLaw.Findings.Bih2657
