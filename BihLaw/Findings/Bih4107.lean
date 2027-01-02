import BihLaw.Findings.Bih4104

/-!
# BIH-4107: the expert commission on the founding of a higher education institution in Kanton Sarajevo: a representative of the applicant is a member (founding rulebook 46/23 čl. 10 st. 1 tač. b) vs no member may be in a conflict of interest with the applicant (Zakon o visokom obrazovanju čl. 42 st. 3)

Formalized in MH-3649.

* Law čl. 42 st. 3: 'Članovi ekspertne komisije ne smiju biti u odnosu sukoba interesa sa podnosiocem zahtjeva, o čemu su dužni dati pisanu izjavu u skladu sa zakonom.'
* Rulebook čl. 10 st. 1: 'Ekspertnu komisiju za ocjenu elaborata za osnivanje visokoškolske ustanove čine: … b) predstavnik podnosioca zahtjeva'.

**Open term.** Neither act says what a conflict of interest is. Whether the applicant's representative is in one is for the Ministry that appoints the commission, under court
review, so the theorem takes it as a hypothesis. What speaks for it: the representative acts for the applicant on the very request the commission judges; the FBiH Zakon o upravnom
postupku čl. 42 tač. 1 shuts an official who is the party's 'punomoćnik ili zakonski zastupnik' out of the case, and by čl. 52 st. 3 a legal person acts through its
'predstavnik odnosno zakonski zastupnik'; the state standards for accreditation commissions (100/11, Prilog, definition h) have a professional interest in the institution
suffice. None of these defines the term of čl. 42.

**Controls**: if one representative is free of such a conflict, nothing collides (`no_collision_if_one_is_free`); if čl. 42 st. 2 ('a prema Pravilniku') made st. 3 give way to the
rulebook, the pair would be settled (`settled_if_law_yields`). That is not taken: st. 2 sends to the rulebook for the appointment 'iz reda istaknutih naučnih radnika i
stručnjaka', and st. 3 has no such words.
-/

namespace BihLaw.Findings.Bih4107

open BihLaw

/-- A request to found a higher education institution for which an expert commission is appointed. People are numbered. -/
structure Request where
  /-- The commission is appointed to judge the founding study ('elaborat'). -/
  judgesFoundingStudy : Bool
  /-- The procedure began after the law 36/22 entered into force, so the rulebook governs it (rulebook čl. 30; law čl. 174). -/
  underRulebook : Bool
  /-- Who can sit as the applicant's representative. -/
  represents : Nat → Bool

/-- Who is appointed. -/
abbrev Commission := Nat → Bool

def lawSource (article : String) : Source := Bih4104.lawSource article

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o postupku osnivanja i utvrđivanja uslova za upis u Registar akreditovanih visokoškolskih ustanova na području Kantona Sarajevo i Registar akreditovanih studijskih programa visokoškolskih ustanova na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 46/23", article }

/-- Čl. 42 st. 3: a person's 'odnos sukoba interesa' with the applicant of a request. -/
def conflictOfInterest : OpenTerm (Request × Nat) :=
  { term := "u odnosu sukoba interesa sa podnosiocem zahtjeva"
    source := lawSource "čl. 42 st. 3"
    decidedBy := "the Ministry, which appoints the commission, under court review of the ruling on the request"
    why := "neither the law nor the rulebook defines a conflict of interest" }

/-- Law čl. 42 st. 3, quoted above. Condition: an expert commission for the founding study. Compliant: no member is in a conflict of interest with the applicant. -/
def noConflictOfInterest : Norm Request Commission :=
  { source := lawSource "čl. 42 st. 3"
    enacted := 20220916
    scope := fun s => s.judgesFoundingStudy = true
    deontic := .duty fun s c => ∀ p, c p = true → ¬ conflictOfInterest.Holds (s, p) }

/-- Rulebook čl. 10 st. 1 tač. b, quoted above. Conditions: an expert commission for the founding study, in a procedure the rulebook governs. Compliant: a representative of the
applicant is a member. -/
def representativeSits : Norm Request Commission :=
  { source := rulebookSource "čl. 10 st. 1 tač. b"
    enacted := 20231103
    scope := fun s => s.judgesFoundingStudy = true ∧ s.underRulebook = true
    deontic := .duty fun s c => ∃ p, s.represents p = true ∧ c p = true }

/-- A private founder asks for a college on 1. 3. 2024; person 1 represents it. -/
def college : Request := { judgesFoundingStudy := true, underRulebook := true, represents := fun p => p == 1 }

/-- **Witness**: the commission is complete only with the founder's representative, and no one in a conflict of interest with the founder may sit in it. If whoever represents the
founder is in such a conflict (the hypothesis), no commission honours both. -/
theorem conflict (h : ∀ p, college.represents p = true → Determined [conflictOfInterest] (college, p)) :
    GenuineConflict noConflictOfInterest representativeSits := by
  refine ⟨college, ⟨Norm.applies_of_no_exceptions rfl rfl, Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (fun h => Rank.noConfusion h) id id⟩
  rintro c ⟨h1, p, hp, hc⟩
  exact h1 p hc (h p hp _ (List.mem_singleton.2 rfl))

/-- The law is the higher norm and the one to apply; that does not remove the collision. -/
theorem law_superior : PrevailsBy .superior noConflictOfInterest representativeSits :=
  ⟨Or.inl ⟨rfl, by decide⟩, id⟩

/-! ## Controls -/

/-- If some representative is in no conflict of interest with the applicant, a commission with that person honours both. -/
theorem no_collision_if_one_is_free {s : Request} {p : Nat} (hp : s.represents p = true) (hf : ¬ conflictOfInterest.Holds (s, p)) :
    ¬ Collide noConflictOfInterest representativeSits s := by
  intro h
  refine h.2.2 (fun q => q == p) ⟨?_, p, hp, by simp⟩
  intro q hq
  have : q = p := by simpa using hq
  exact this ▸ hf

/-- Čl. 42 st. 2 read as a clause by which st. 3 gives way to the rulebook. -/
def lawYields : Norm Request Commission :=
  { noConflictOfInterest with yields := fun src => src.act = (rulebookSource "").act }

theorem settled_if_law_yields : Settled representativeSits lawYields :=
  Bih4104.settled_of_law_yields rfl rfl rfl id

end BihLaw.Findings.Bih4107
