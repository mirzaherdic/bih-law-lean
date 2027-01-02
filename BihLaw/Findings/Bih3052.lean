import BihLaw.Defeasible

/-!
# BIH-3052: residence on a work permit after a change of post within the same legal person, with only proof that a new permit was asked for: ends 30 days after the old permit (state Zakon o strancima čl. 67 st. 3, 4) vs does not end (rulebook čl. 36 st. 4)

Formalized in MH-2119.

**The law**, čl. 67 st. 3: 'U roku od 30 dana od dana prestanka važenja radne dozvole prestaje važiti i odobrenje privremenog boravka.' Two exceptions follow. St. 4: the residence does not end if during it the foreigner 'promijeni radno mjesto unutar istog pravnog lica, te u roku iz stava (3) ovog člana Službi dostavi
novu radnu dozvolu'. St. 5: nor if the foreigner 'promijeni poslodavca, te u roku iz stava (3) ovog člana Službi dostavi novu radnu dozvolu ili dokaz o pokrenutom postupku za izdavanje nove radne dozvole'. Čl. 93 st. 1 tač. g repeats st. 3 as a ground on which residence ends; st. 5: the Service issues the ruling on it.

**The rulebook**, čl. 36 st. 4: the residence does not end 'ako u toku trajanja odobrenog privremenog boravka u BiH promijeni radno mjesto unutar istog pravnog lica ili promijeni poslodavca, ako u roku od 30 dana od dana prestanka važenja prethodno izdate radne dozvole Službi dostavi novu radnu dozvolu ili dokaz
o pokrenutom postupku za izdavanje nove radne dozvole i zahtjev za produženje privremenog boravka po istom osnovu podnese u roku iz člana 82. Zakona' (60 to 15 days before the residence expires, čl. 82 st. 5).

**No argument a contrario is needed.** That the residence ends is the general rule of st. 3; the proof of a pending procedure saves it only where an exception says so, and st. 5 says so for a change of employer alone. Two paragraphs side by side, equal but for these words, show that the difference is meant.
`no_collision_if_proof_enough` is the control for the other reading (the proof counts for a change of post too).

**The doubt: may the foreigner stay anyway?** A timely application for extension lets the foreigner stay until the final decision (čl. 82 st. 7). That is leave to remain in BiH while the application is pending; it is not the approved residence, whose end the Service must establish by a ruling under čl. 93 st. 5. So the
norms are written as what each says of the residence itself after the thirtieth day.

**The witness** needs a permit that ends before its time: residence is approved for the time of the permit and 30 days more (st. 3), so after a permit that ran its full time it would expire by itself.

**Priority.** A bylaw against its law: neither *specialis* nor *posterior* reaches across ranks; the law is the norm to apply (`law_prevails`).
-/

namespace BihLaw.Findings.Bih3052

open BihLaw

/-- Temporary residence approved on a work permit that has ceased. Days are counted from the day the permit ceased. -/
structure Residence where
  /-- approved on the basis of a work permit -/
  onWorkPermit : Bool
  /-- during the residence the foreigner changed the post within the same legal person -/
  changedPost : Bool
  /-- during the residence the foreigner changed the employer -/
  changedEmployer : Bool
  /-- day on which a new work permit was given to the Service -/
  newPermit : Option Nat
  /-- day on which proof of a procedure for a new permit was given to the Service -/
  proof : Option Nat
  /-- day on which the application for extension on the same ground was filed -/
  extension : Option Nat
  /-- day on which the approved period of residence expires by itself -/
  expires : Nat
  /-- the day looked at -/
  today : Nat
  deriving Repr

/-- Whether the Service treats the residence as ended on the day looked at (law čl. 93 st. 5) or as in force. -/
inductive Status where
  | ended
  | inForce
  deriving DecidableEq, Repr

/-- Something was given to the Service within the 30 days. -/
def InTime : Option Nat → Prop
  | some d => d ≤ 30
  | none => False

/-- The application was filed in the time of čl. 82 st. 5: at the earliest 60 and at the latest 15 days before the residence expires. -/
def ExtensionInTime (s : Residence) : Prop := ∃ d, s.extension = some d ∧ d + 15 ≤ s.expires ∧ s.expires ≤ d + 60

def law (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima",
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23", article }

def rulebook : Source :=
  { jurisdiction := .state, rank := .bylaw, act := "Pravilnik o ulasku i boravku stranaca",
    gazette := "Službeni glasnik BiH 25/16, 83/22, 57/24", article := "čl. 36 st. 4" }

/-- Law čl. 67 st. 4: a change of post and a new permit in time. -/
def newPermitForPost : Exception Residence :=
  { source := law "čl. 67 st. 4", holds := fun s => s.changedPost = true ∧ InTime s.newPermit }

/-- Law čl. 67 st. 5: a change of employer and a new permit, or proof that it was asked for, in time. -/
def permitOrProofForEmployer : Exception Residence :=
  { source := law "čl. 67 st. 5"
    holds := fun s => s.changedEmployer = true ∧ (InTime s.newPermit ∨ InTime s.proof) }

/-- Law čl. 67 st. 3 (quoted above), with its exceptions: after 30 days from the end of the permit the residence has ended. -/
def residenceEnds : Norm Residence Status :=
  { source := law "čl. 67 st. 3, 4"
    scope := fun s => s.onWorkPermit = true ∧ 30 < s.today
    exceptions := [newPermitForPost, permitOrProofForEmployer]
    deontic := .duty fun _ c => c = .ended }

/-- Rulebook čl. 36 st. 4 (quoted above): the residence does not end; that it expires by itself later is left out of the scope. -/
def residenceContinues : Norm Residence Status :=
  { source := rulebook
    scope := fun s => s.onWorkPermit = true ∧ (s.changedPost = true ∨ s.changedEmployer = true) ∧
      (InTime s.newPermit ∨ InTime s.proof) ∧ ExtensionInTime s ∧ s.today ≤ s.expires
    deontic := .duty fun _ c => c = .inForce }

/-- Witness: the permit ceased when the foreigner changed the post in the same company, 60 days before the residence expires. On day 10 they gave the Service proof that a new permit was asked for, on day 20 they applied for extension (40 days before the expiry). On day 31 there is no new permit. -/
def witness : Residence :=
  { onWorkPermit := true, changedPost := true, changedEmployer := false, newPermit := none, proof := some 10,
    extension := some 20, expires := 60, today := 31 }

theorem law_applies : residenceEnds.applies witness := by
  refine ⟨⟨rfl, by decide⟩, ?_⟩
  intro e he
  rcases List.mem_cons.1 he with h | h
  · rw [h]; exact fun hp => hp.2
  · rw [List.mem_singleton.1 h]; exact fun hp => Bool.noConfusion hp.1

theorem rulebook_applies : residenceContinues.applies witness :=
  Norm.applies_of_no_exceptions rfl
    ⟨rfl, Or.inl rfl, Or.inr (by show 10 ≤ 30; decide), ⟨20, rfl, by decide, by decide⟩, by decide⟩

theorem collide : Collide residenceEnds residenceContinues witness :=
  ⟨law_applies, rulebook_applies, fun _ h => Status.noConfusion (h.1.symm.trans h.2)⟩

/-- On day 31 the law has ended the residence: the post was changed and only proof of a procedure was given, which st. 4 does not accept. The rulebook says that it has not ended. The Service cannot treat it as both. -/
theorem conflict : GenuineConflict residenceEnds residenceContinues :=
  ⟨witness, collide, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails : Prevails residenceEnds residenceContinues witness :=
  (superior_beats_posterior (a := residenceEnds) (b := residenceContinues) rfl (by decide) (fun h => h) (fun h => h)
    collide.1 collide.2.1).2

/-- Control: after a change of employer the law accepts the proof too, and nothing collides. -/
theorem no_collision_for_employer (s : Residence) (h : s.changedEmployer = true) : ¬ Collide residenceEnds residenceContinues s :=
  fun hc => hc.1.2 permitOrProofForEmployer (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ⟨h, hc.2.1.1.2.2.1⟩

/-- The reading not taken: the proof of a pending procedure is enough for a change of post too. -/
def residenceEndsIfNoProof : Norm Residence Status :=
  { residenceEnds with
    exceptions := [{ source := law "čl. 67 st. 4", holds := fun s => s.changedPost = true ∧ (InTime s.newPermit ∨ InTime s.proof) },
      permitOrProofForEmployer] }

/-- Control: on that reading the rulebook only repeats the law. -/
theorem no_collision_if_proof_enough : ¬ GenuineConflict residenceEndsIfNoProof residenceContinues := by
  intro ⟨s, h⟩
  obtain ⟨_, hch, hdoc, _⟩ := h.1.2.1.1
  rcases hch with hp | he
  · exact h.1.1.2 _ (List.mem_cons_self _ _) ⟨hp, hdoc⟩
  · exact h.1.1.2 permitOrProofForEmployer (List.mem_cons_of_mem _ (List.mem_singleton.2 rfl)) ⟨he, hdoc⟩

end BihLaw.Findings.Bih3052
