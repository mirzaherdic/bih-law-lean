import BihLaw.Defeasible

/-!
# BIH-4107, second formalization (MH-3939)

Written from the claim and the articles alone. The Ministry appoints an expert commission that assesses the study on founding a
higher education institution in Kanton Sarajevo. The law forbids its members to be in a conflict of interest with the applicant
(čl. 42 st. 3). The founding rulebook puts 'predstavnik podnosioca zahtjeva' on that commission (čl. 10 st. 1 tač. b).

Neither act says what a conflict of interest is, so it is an open term of the person, and the theorem takes as its hypothesis
that whoever represents the applicant is in one. For it speaks the FBiH Zakon o upravnom postupku čl. 42 tač. 1: an official who
is the party's 'punomoćnik ili zakonski zastupnik' is excluded from the case. Against it speaks čl. 10 st. 5 of the rulebook, by
which all members, the applicant's representative too, sign that there is no conflict of interest. Without the hypothesis nothing
collides where the applicant has a representative free of such a conflict; that is proved as a control.

The norms are of different rank, so `enacted` is left out.
-/

namespace BihLaw.Findings.Bih4107CrossCheck

/-- A procedure before the Ministry. -/
structure Situation where
  /-- A request to found a higher education institution, whose study ('elaborat') is to be assessed (law čl. 41, 42 st. 1;
  rulebook čl. 8, 10, 11 st. 1). -/
  foundingRequest : Bool
  deriving Repr, DecidableEq

/-- A person who may sit on the commission. -/
structure Person where
  /-- 'predstavnik podnosioca zahtjeva' -/
  representsApplicant : Bool
  /-- The person works for the applicant or is paid by it. -/
  paidByApplicant : Bool
  deriving Repr, DecidableEq

/-- The commission the Ministry appoints: its members. -/
abbrev Conduct := List Person

def lawSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law, act := "Zakon o visokom obrazovanju"
    gazette := "Službene novine Kantona Sarajevo 36/22, 28/25", article := article }

def rulebookSource (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .bylaw
    act := "Pravilnik o postupku osnivanja i utvrđivanja uslova za upis u Registar akreditovanih visokoškolskih ustanova na području Kantona Sarajevo i Registar akreditovanih studijskih programa visokoškolskih ustanova na području Kantona Sarajevo"
    gazette := "Službene novine Kantona Sarajevo 46/23", article := article }

/-- 'u odnosu sukoba interesa sa podnosiocem zahtjeva' (law čl. 42 st. 3), said of a member. -/
def conflictOfInterest : OpenTerm Person :=
  { term := "u odnosu sukoba interesa sa podnosiocem zahtjeva"
    source := lawSource "čl. 42 st. 3"
    decidedBy := "Ministarstvo koje imenuje komisiju; sud u upravnom sporu"
    why := "Neither the law nor the rulebook defines a conflict of interest or says whether representing the applicant is one." }

/-- Čl. 42 st. 3: "Članovi ekspertne komisije ne smiju biti u odnosu sukoba interesa sa podnosiocem zahtjeva, o čemu su dužni dati
pisanu izjavu u skladu sa zakonom." It holds for every member, without an exception. -/
def noMemberInConflict : Norm Situation Conduct :=
  { source := lawSource "čl. 42 st. 3"
    scope := fun s => s.foundingRequest = true
    deontic := .duty fun _ c => ∀ p ∈ c, ¬ conflictOfInterest.Holds p }

/-- Rulebook čl. 10 st. 1: "Ekspertnu komisiju za ocjenu elaborata za osnivanje visokoškolske ustanove čine: a) dva predstavnika
Ministarstva; b) predstavnik podnosioca zahtjeva; c) po jedan član naučne, odnosno umjetničke oblasti za svaki studijski program
…; d) vanjski članovi, eksperti za pojedine segmenta elaborata." Only item b is used; the other items and the odd number of
members (st. 2) can be met beside it. -/
def applicantRepresented : Norm Situation Conduct :=
  { source := rulebookSource "čl. 10 st. 1"
    scope := fun s => s.foundingRequest = true
    deontic := .duty fun _ c => ∃ p ∈ c, p.representsApplicant = true }

/-- A request to found an institution. -/
def witness : Situation := { foundingRequest := true }

theorem collide (s : Situation) (hs : s.foundingRequest = true)
    (h : ∀ p : Person, p.representsApplicant = true → Determined [conflictOfInterest] p) :
    Collide applicantRepresented noMemberInConflict s :=
  ⟨Norm.applies_of_no_exceptions rfl hs, Norm.applies_of_no_exceptions rfl hs,
    fun _ ⟨⟨p, hp, hr⟩, hn⟩ => hn p hp (h p hr _ (List.Mem.head _))⟩

/-- **BIH-4107.** If whoever represents the applicant is in a conflict of interest with it, no commission keeps both: the rulebook
wants that person on it, the law keeps them off. A bylaw against its law: no rule settles it. -/
theorem conflict (h : ∀ p : Person, p.representsApplicant = true → Determined [conflictOfInterest] p) :
    GenuineConflict applicantRepresented noMemberInConflict :=
  ⟨witness, collide witness rfl h, unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The law is the norm to apply. -/
theorem law_prevails (h : ∀ p : Person, p.representsApplicant = true → Determined [conflictOfInterest] p) :
    Prevails noMemberInConflict applicantRepresented witness :=
  have hc := collide witness rfl h
  (superior_beats_posterior (a := noMemberInConflict) (b := applicantRepresented) rfl (by decide) (fun h => h)
    (fun h => h) hc.2.1 hc.1).2

/-- Control: one representative of the applicant who is in no conflict of interest is enough for both rules to be kept. -/
theorem no_conflict_if_some_representative_free (p : Person) (hr : p.representsApplicant = true)
    (hf : ¬ conflictOfInterest.Holds p) : ¬ GenuineConflict applicantRepresented noMemberInConflict := by
  intro ⟨_, ⟨_, _, hc⟩, _⟩
  refine hc [p] ⟨⟨p, List.Mem.head _, hr⟩, ?_⟩
  intro q hq
  cases hq with
  | head => exact hf
  | tail _ h => cases h

/-- Control: if čl. 42 st. 2 (the commission is appointed 'prema Pravilniku o postupku osnivanja …') made st. 3 give way to the
rulebook, the pair would be settled. Not taken: st. 3 follows that reference and limits whom the Ministry may appoint. -/
theorem settled_if_law_yields :
    Settled applicantRepresented { noMemberInConflict with yields := fun src => src.rank = .bylaw } := by
  refine ⟨⟨.express, rfl, Or.inl rfl⟩, ?_⟩
  intro β hp
  cases β with
  | specialis => exact absurd hp.2.1 (by unfold SameRank; decide)
  | posterior => exact absurd hp.2.1 (by unfold SameRank; decide)
  | superior => exact hp.2 rfl
  | express => exact hp.elim (fun h => h) (fun h => h.1)

end BihLaw.Findings.Bih4107CrossCheck
