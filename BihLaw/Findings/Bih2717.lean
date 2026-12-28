import BihLaw.Defeasible

/-!
# BIH-2717: a candidate selected for the boards or as director of a federal institution of social protection is asked for a police certificate of no convictions (decree 95/22 čl. 28 st. 1, čl. 29 st. 2) vs nobody may demand such proof from citizens (FBiH Zakon o krivičnom postupku čl. 227 st. 4)

Formalized in MH-2673. Decree: Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim
ustanovama socijalne zaštite (Službene novine Federacije BiH 95/22). Laws: Zakon o krivičnom postupku Federacije Bosne i Hercegovine ("ZKP", 35/03 to 74/20), an unofficial
consolidation in `corpus/`; Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine ("ZUSZ", 64/22).

* Decree čl. 27: before the final appointment the Ministry (boards) or the governing board (director) sends the selected candidate a written notice of the selection.
* Decree čl. 28 st. 1: 'Uz pisanu obavijest iz člana 27. ove uredbe od svakog se pojedinog odabranog kandidata traži i dostavljanje dokaza o nepostojanju zapreka za njegovo
  imenovanje'. St. 2 and 3: 15 days; who does not deliver the proof 'ne može biti imenovan'.
* Decree čl. 29 st. 2: 'Kao dokument kojim dokazuje neosuđivanost za kaznena djela utvrđena odredbama člana 48. stav (1) tač. b), c) i d), člana 56. … ili člana 63. … Zakona,
  kandidat dostavlja uvjerenje ili potvrdu nadležnog organa unutrašnjih poslova.'
* ZKP čl. 227 st. 4: 'Niko nema pravo tražiti od građana da podnose dokaze o svojoj osuđivanosti, odnosno neosuđivanosti.'
* ZUSZ čl. 48, 56, 63 tač. b to d: a person convicted of the listed offences cannot be appointed. They do not say how that is established.
* ZUSZ čl. 47 st. 3 (likewise čl. 55 st. 3, čl. 62 st. 4, čl. 89 st. 12): 'Bliže uslove u pogledu postupka za dokazivanje ispunjenosti opštih i posebnih uslova za imenovanje … i
  potrebne dokumentacije utvrđuje Vlada Federacije'.

**Shape.** 'Od svakog se … kandidata traži' orders the sender of the notice to demand the proof, and čl. 29 st. 2 says which document it is. So it is a duty to demand against a duty not
to demand; no handling honours both. This is more than in BIH-2150 to 2152, where the text binds the applicant and the authority *may* demand what is missing. If the decree is read as
only allowing the demand, the pair still collides (`conflict_if_only_allowed`).

**Whom 'niko' binds.** The reading of BIH-2149 to 2152: everybody, also outside criminal proceedings. St. 1 to 3 govern the use of the record outside the proceedings, and st. 5 makes
the article a special rule also against the law on access to information. On the narrow reading, only those who act in criminal proceedings (ZKP čl. 1), nothing collides
(`no_conflict_if_only_proceedings`). The bar on convicted persons itself is not touched, nor is a certificate handed in unasked.

**Does ZUSZ, the later law, lift the ban?** Not on the reading taken. Čl. 47 st. 3 and its parallels leave to the Government the documents that prove the 'opšti i posebni uslovi' of čl. 47, 55
and 62; the 'zapreke' are in other articles (48, 56, 63), and neither these nor the clause name a certificate or depart from the ZKP. On the reading not taken nothing collides
(`no_conflict_if_delegated`).

**Priority.** One legal order, a bylaw against a law: the ZKP prevails (`law_prevails`), which does not settle the pair but makes the demand unlawful.
-/

namespace BihLaw.Findings.Bih2717

/-- The office the candidate is to be appointed to (decree čl. 2; čl. 28 st. 1 tač. a to c). -/
inductive Position where
  | governingBoard
  | supervisoryBoard
  | director
  deriving DecidableEq, Repr

/-- A person in the appointment procedure of a federal institution of social protection. -/
structure Candidate where
  position : Position
  /-- selected from the list of successful candidates (decree čl. 25, 26) -/
  selected : Bool
  /-- the notice of the selection is being sent, before the final appointment (decree čl. 27) -/
  noticeSent : Bool
  /-- a citizen, one of the 'građani' of the ZKP; decree čl. 13 tač. a asks citizenship of BiH of every candidate -/
  citizen : Bool
  deriving Repr

/-- What the sender of the notice (the Ministry for the boards, the governing board for the director) does about the bar on convicted persons. -/
inductive Handling where
  /-- demands that the candidate deliver the police certificate of no convictions -/
  | demandsCertificate
  /-- does not demand it -/
  | doesNotDemand
  deriving DecidableEq, Repr

def decreeSource : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite",
    gazette := "Službene novine Federacije BiH 95/22", article := "čl. 28 st. 1, čl. 29 st. 2" }

def zkpSource : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o krivičnom postupku Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 35/03, 37/03 (ispr.), 56/03 (ispr.), 78/04, 28/05, 55/06, 27/07, 53/07, 9/09, 12/10, 8/13, 59/14, 74/20", article := "čl. 227 st. 4" }

/-- Decree čl. 28 st. 1 with čl. 27 and čl. 29 st. 2 (quoted above). Conditions: a selected candidate, for any of the three offices, to whom the notice of the selection is sent.
Compliant: the certificate is demanded. -/
def mustDemand : Norm Candidate Handling :=
  { source := decreeSource
    scope := fun s => s.selected = true ∧ s.noticeSent = true
    deontic := .duty fun _ h => h = .demandsCertificate }

/-- ZKP čl. 227 st. 4 (quoted above). Conditions: a citizen; `bindsAll` is the reading of 'niko'. Compliant: the certificate is not demanded. -/
def noDemand (bindsAll : Prop) : Norm Candidate Handling :=
  { source := zkpSource
    scope := fun s => bindsAll ∧ s.citizen = true
    deontic := .duty fun _ h => h ≠ .demandsCertificate }

def witness (p : Position) : Candidate := { position := p, selected := true, noticeSent := true, citizen := true }

/-- For each of the three offices. -/
theorem conflict_for_every_position (p : Position) : GenuineConflictAt mustDemand (noDemand True) (witness p) :=
  ⟨⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩, fun _ h => h.2 h.1⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The witness in words: a citizen of BiH is selected from the list of successful candidates for director, and the governing board sends the notice of the selection. The decree
orders the board to demand with it the police certificate of no convictions; the law gives nobody the right to demand it of a citizen. -/
theorem conflict : GenuineConflict mustDemand (noDemand True) :=
  ⟨witness .director, conflict_for_every_position .director⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails : Prevails (noDemand True) mustDemand (witness .director) :=
  (superior_beats_posterior (a := noDemand True) (b := mustDemand) rfl (by decide) (fun h => h) (fun h => h)
    (Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩) (Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩)).2

/-! ## Controls -/

/-- The decree read as only allowing the demand. -/
def mayDemand : Norm Candidate Handling :=
  { mustDemand with deontic := .permission fun _ h => h = .demandsCertificate }

theorem conflict_if_only_allowed : GenuineConflict mayDemand (noDemand True) :=
  ⟨witness .director,
    ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl⟩, Norm.applies_of_no_exceptions rfl ⟨trivial, rfl⟩, .demandsCertificate, rfl, fun h => h rfl⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The reading not taken: čl. 227 st. 4 binds only those who act in criminal proceedings. -/
theorem no_conflict_if_only_proceedings : ¬ GenuineConflict mustDemand (noDemand False) :=
  fun ⟨_, h, _⟩ => h.2.1.1.1

/-- ZKP čl. 227 st. 4 if the enabling clauses of the ZUSZ took the proof of the 'zapreke' out of it. -/
def noDemandUnlessDelegated : Norm Candidate Handling :=
  { noDemand True with
    exceptions := [{ source := { jurisdiction := .fbih, rank := .law, act := "Zakon o ustanovama socijalne zaštite Federacije Bosne i Hercegovine",
                                 gazette := "Službene novine Federacije BiH 64/22", article := "čl. 47 st. 3, čl. 55 st. 3, čl. 62 st. 4" }
                     holds := mustDemand.scope }] }

/-- The reading not taken: the later law lets the Government have the certificate demanded. -/
theorem no_conflict_if_delegated : ¬ GenuineConflict mustDemand noDemandUnlessDelegated :=
  fun ⟨_, h, _⟩ => h.2.1.2 _ (List.mem_singleton.2 rfl) h.1.1

end BihLaw.Findings.Bih2717
