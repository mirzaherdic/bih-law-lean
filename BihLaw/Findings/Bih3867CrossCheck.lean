import BihLaw.Defeasible

/-!
# BIH-3867, blind cross-check (MH-2595)

Independent second formalization, from the claim and the corpus text only. A defendant asks for a court decision on a misdemeanour
order and does not come to the hearing. Čl. 187 has the court decide the case on the evidence; čl. 188 has it find the order final.
Until 90/23, čl. 187 covered only hearings set on a request to start proceedings, and the two articles did not meet. 90/23 čl. 6
added the words 'i zahtjeva za sudsko odlučivanje' to čl. 187 st. 1 and left čl. 188 as it was.
-/

namespace BihLaw.Findings.Bih3867CrossCheck

/-- Zakon o prekršajima Republike Srpske, at the article given. -/
def law (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o prekršajima Republike Srpske"
    gazette := "Službeni glasnik Republike Srpske 63/14, 110/16, 100/17, 90/23"
    article }

/-- The request on which the court set the hearing (čl. 162 st. 1). A case has one of them: an order is issued, or, when that is
not possible, a request to start proceedings is filed (čl. 147, 157 st. 1). -/
inductive Basis where
  /-- 'zahtjev za pokretanje prekršajnog postupka', filed by the authorised body or the injured party -/
  | startProceedings
  /-- 'zahtjev za sudsko odlučivanje', filed by the defendant against an order (čl. 154), or deemed filed (čl. 153 st. 2) -/
  | courtDecision
  deriving DecidableEq

/-- A hearing in a misdemeanour case, as the judge finds it on opening (čl. 186). -/
structure Situation where
  basis : Basis
  /-- the defendant (for a legal person, its representative) came -/
  defendantCame : Bool
  /-- the defendant was duly summoned -/
  dulySummoned : Bool
  /-- the defendant gave a reason for the absence and the court accepted it; false where no reason was given -/
  absenceJustified : Bool
  /-- the defendant accepted liability in a written statement (čl. 162 st. 6) -/
  acceptedInWriting : Bool
  /-- the applicant, or the representative of the body that issued the order, came -/
  applicantCame : Bool
  minor : Bool
  /-- a ground for discontinuing (čl. 181) or interrupting (čl. 180) the proceedings exists -/
  mustStop : Bool
  /-- the court has ordered that the defendant be brought in, instead of going on without them (čl. 168) -/
  broughtIn : Bool
  /-- a new hearing after restoration to the previous state (čl. 135 st. 1) -/
  afterRestoration : Bool

/-- How the court ends the case at that hearing. These are alternatives. A finding that the order is final leaves the sanction of the
order in force; a decision on the evidence puts the court's own finding, of liability or not, and its own sanction (which may be
higher, čl. 154 st. 4) in its place. Čl. 134 st. 1 names them as two different outcomes ('proglašen krivim u odsustvu …, odnosno …
utvrdio da je prekršajni nalog konačan'), and čl. 135 st. 1 sets aside 'prekršajni nalog ili odluku'. -/
inductive Outcome where
  | decidesOnEvidence
  | findsOrderFinal
  | other
  deriving DecidableEq

/-- čl. 80 st. 1: 'Maloljetniku se ne može suditi u odsustvu.' -/
def minorDefendant : Exception Situation := ⟨law "čl. 80 st. 1", fun s => s.minor = true⟩

/-- čl. 189 st. 1 (the applicant does not come: discontinuance) and čl. 190 st. 1 and 2 (neither comes: discontinuance, or the order
becomes final). Both have rules of their own. -/
def applicantAbsent : Exception Situation := ⟨law "čl. 189 st. 1, čl. 190 st. 1, 2", fun s => s.applicantCame = false⟩

/-- čl. 180 st. 1 and čl. 181: the court interrupts or discontinues the proceedings. -/
def stopped : Exception Situation := ⟨law "čl. 180 st. 1, čl. 181", fun s => s.mustStop = true⟩

/-- čl. 168: the court may order that the defendant be brought in, unless it can decide without hearing them. -/
def bringingIn : Exception Situation := ⟨law "čl. 168", fun s => s.broughtIn = true⟩

/-- čl. 135 st. 3: a defendant who misses the new hearing: 'sud će prvobitni prekršajni nalog ili odluku ostaviti na snazi'. -/
def newHearing : Exception Situation := ⟨law "čl. 135 st. 3", fun s => s.afterRestoration = true⟩

def carvedOut : List (Exception Situation) := [minorDefendant, applicantAbsent, stopped, bringingIn, newHearing]

/-- čl. 187 st. 1: 'Ako na pretres koji je zakazan na osnovu zahtjeva za pokretanje prekršajnog postupka i zahtjeva za sudsko
odlučivanje ne dođe okrivljeni koji je uredno pozvan i ne opravda izostanak, ili okrivljeni koji je pismenim izjašnjenjem prihvatio
odgovornost, sud će, na osnovu dokaza … donijeti odluku u odsustvu okrivljenog.' The 'i' between the two requests lists two kinds of
hearing: no hearing is set on both. -/
def decideInAbsence : Norm Situation Outcome where
  source := law "čl. 187 st. 1"
  scope s := (s.basis = .startProceedings ∨ s.basis = .courtDecision) ∧ s.defendantCame = false ∧
    ((s.dulySummoned = true ∧ s.absenceJustified = false) ∨ s.acceptedInWriting = true)
  exceptions := carvedOut
  deontic := .duty fun _ c => c = .decidesOnEvidence

/-- čl. 188 st. 1: 'Ako na pretres, koji je zakazan na osnovu zahtjeva za sudsko odlučivanje, ne dođe okrivljeni, smatraće se da je
prihvatio odgovornost za prekršaj propuštanjem.' st. 2: 'U slučaju iz stava 1. ovog člana sud će rješenjem utvrditi da je prekršajni
nalog konačan i izvršan danom donošenja rješenja'. Unlike čl. 187, 189 and 190 st. 2, it does not ask for a due summons. -/
def orderFinal : Norm Situation Outcome where
  source := law "čl. 188 st. 1, 2"
  scope s := s.basis = .courtDecision ∧ s.defendantCame = false
  exceptions := carvedOut
  deontic := .duty fun _ c => c = .findsOrderFinal

/-- An adult asked for a court decision on an order, was duly summoned, and neither came nor gave a reason. The representative of the
body that issued the order came. It is the first hearing, and nothing stops the case. -/
def witness : Situation :=
  { basis := .courtDecision, defendantCame := false, dulySummoned := true, absenceJustified := false, acceptedInWriting := false
    applicantCame := true, minor := false, mustStop := false, broughtIn := false, afterRestoration := false }

/-- The same absence at a hearing set on a request to start proceedings: only čl. 187. -/
def onStartRequest : Situation := { witness with basis := .startProceedings }

/-- An absent defendant whom the summons did not reach: only čl. 188, as written. -/
def notSummoned : Situation := { witness with dulySummoned := false }

theorem not_carved_out : ∀ e ∈ carvedOut, ¬ e.holds witness := by
  simp [carvedOut, minorDefendant, applicantAbsent, stopped, bringingIn, newHearing, witness]

theorem collide : Collide decideInAbsence orderFinal witness := by
  refine ⟨⟨by simp [decideInAbsence, witness], not_carved_out⟩, ⟨by simp [orderFinal, witness], not_carved_out⟩, ?_⟩
  intro c ⟨h1, h2⟩
  have h1' : c = .decidesOnEvidence := h1
  have h2' : c = .findsOrderFinal := h2
  rw [h1'] at h2'
  cases h2'

/-- The conditions cross, both norms stand in one act, and no clause orders them. -/
theorem unsettled : ¬ Settled decideInAbsence orderFinal ∧ ¬ Settled orderFinal decideInAbsence :=
  unsettled_within_act_of_incomparable rfl
    (not_moreSpecific_of (t := onStartRequest) (by simp [decideInAbsence, onStartRequest, witness])
      (by simp [orderFinal, onStartRequest, witness]))
    (not_moreSpecific_of (t := notSummoned) (by simp [orderFinal, notSummoned, witness])
      (by simp [decideInAbsence, notSummoned, witness]))
    (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)

/-- The witness falls under both articles: the hearing was set on the defendant's request for a court decision, and the duly summoned
defendant stayed away without a reason. Čl. 187 has the court decide on the evidence; čl. 188 has it find the order final. -/
theorem conflict : GenuineConflict decideInAbsence orderFinal := ⟨witness, collide, unsettled⟩

/-! ## Controls -/

/-- Čl. 187 st. 1 as it stood before 90/23, without 'i zahtjeva za sudsko odlučivanje'. -/
def decideBefore2023 : Norm Situation Outcome :=
  { decideInAbsence with scope := fun s => decideInAbsence.scope s ∧ s.basis = .startProceedings }

/-- Before 90/23 no hearing fell under both articles: the amendment made the conflict. -/
theorem no_collision_before_2023 (s : Situation) : ¬ Collide decideBefore2023 orderFinal s := by
  intro hc
  have h1 : s.basis = .startProceedings := hc.1.1.2
  have h2 : s.basis = .courtDecision := hc.2.1.1.1
  rw [h1] at h2
  cases h2

/-- Čl. 188 with the due summons and the missing excuse read into it from čl. 186. -/
def orderFinalIfSummoned : Norm Situation Outcome :=
  { orderFinal with scope := fun s => orderFinal.scope s ∧ s.dulySummoned = true ∧ s.absenceJustified = false }

/-- The main objection: so read, čl. 188 is the narrower rule and would prevail. -/
theorem settled_if_summons_read_in : Settled orderFinalIfSummoned decideInAbsence := by
  refine settled_specialis_within_act rfl rfl rfl ⟨?_, onStartRequest, ?_, ?_⟩ (fun _ h => h) (fun _ h => h) (fun _ h => h)
  · intro t ⟨⟨h1, h2⟩, h3, h4⟩
    exact ⟨Or.inr h1, h2, Or.inl ⟨h3, h4⟩⟩
  · simp [decideInAbsence, onStartRequest, witness]
  · simp [orderFinalIfSummoned, orderFinal, onStartRequest, witness]

/-- The rule 90/23 added to čl. 187 st. 1, taken alone: a duly summoned defendant, no excuse, a hearing on a request for a court
decision. -/
def addedRule : Norm Situation Outcome :=
  { decideInAbsence with
    scope := fun s => s.basis = .courtDecision ∧ s.defendantCame = false ∧ s.dulySummoned = true ∧ s.absenceJustified = false }

/-- The answer: that added rule has exactly the conditions of čl. 188 so read, so neither is special to the other. Letting čl. 188
prevail would leave the words added for this very case without effect in it. -/
theorem conflict_with_added_rule : GenuineConflict addedRule orderFinalIfSummoned := by
  refine ⟨witness, ⟨⟨by simp [addedRule, witness], not_carved_out⟩,
    ⟨by simp [orderFinalIfSummoned, orderFinal, witness], not_carved_out⟩, collide.2.2⟩, ?_⟩
  refine unsettled_within_act rfl rfl (fun t => ?_) (fun _ h => h) (fun _ h => h) (fun _ h => h) (fun _ h => h)
  constructor
  · intro ⟨h1, h2, h3, h4⟩
    exact ⟨⟨h1, h2⟩, h3, h4⟩
  · intro ⟨⟨h1, h2⟩, h3, h4⟩
    exact ⟨h1, h2, h3, h4⟩

end BihLaw.Findings.Bih3867CrossCheck
