import BihLaw.Defeasible

/-!
# BIH-1936: child born in the Federation of one FBiH and one RS parent: entry of citizenship on birth there alone (FBiH Zakon o državljanstvu čl. 5 st. 1 tač. f, čl. 39 st. 1) vs only with the parents' consent or entry by the FBiH parent (rulebook 85/16 čl. 15 st. 1 tač. f, čl. 42 st. 1, čl. 44 st. 1)

Formalized in MH-1401. FBiH citizenship law ("law", 34/16); rulebook (85/16, 38/22, 26/25); state Zakon o državljanstvu BiH (official consolidated text, 22/16).

* Law čl. 5 st. 1: 'Dijete rođeno nakon stupanja na snagu Ustava Bosne i Hercegovine stiče državljanstvo Federacije porijeklom: … f) ako je jedan od roditelja djeteta u
  vrijeme rođenja dijeteta imao državljanstvo Federacije, a drugi roditelj imao državljanstvo Republike Srpske, dijete stiče državljanstvo Federacije ako je rođeno na
  teritoriji Federacije.' Consent stands only in tač. e, for a child born abroad.
* Law čl. 39 st. 1: citizenship 'upisuje se u matičnu knjigu rođenih bez donošenja posebnog rješenja kada se utvrdi da lice ispunjava uvjete za sticanje državljanstva
  Federacije prema čl. 5., 6. i 7. ovog zakona'.
* Rulebook čl. 15 st. 1 tač. f: 'Pored navedenih dokaza, za dijete je potrebno priložiti i sljedeće: ovjerenu izjavu oba roditelja da su saglasni da dijete stekne
  državljanstvo Federacije, a ako nisu saglasni, potreban je dokaz da je roditelj koji je upisao dijete u matičnu knjigu u to vrijeme imao državljanstvo Federacije'.
* Rulebook čl. 42 st. 1: the entry is made 'kada matičar na osnovu dokaza iz člana 15. stav (1) … utvrdi da su ispunjeni uvjeti'; čl. 42 st. 3 asks for 'sve potrebne
  dokaze'; čl. 44 st. 1: otherwise a decision 'kojim se odbija prijava (zahtjev) stranke'.

**The state law does not ask for consent.** The candidate left this open, as that law was not in the corpus. Čl. 28 st. 2: where the parents hold the citizenship of
different entities, the child will 'a) steći državljanstvo entiteta u kojem je rođeno, i b) ako je rođeno u inostranstvu, … 1) steći državljanstvo entiteta kako je to
dogovoreno među roditeljima'. An agreement counts only for a birth abroad.

**Is the rulebook only about evidence?** The papers of its first sentence prove what tač. f of the law asks for: birth in the Federation and the citizenship of each
parent. The consent, and who had the child entered, prove none of these. They are the conditions of tač. e, copied into tač. f. The rulebook calls them needed
('potrebno', 'potreban') and has no words for going without them. An official who enters citizenship 'bez potrebne dokumentacije' is fined (law čl. 46 st. 1 tač. a).
Law čl. 43 st. 4 and state law čl. 39 st. 4 allow other proof of data that cannot be had; a refused consent is not such data.
A registrar may still disregard the extra papers; the rulebook would then be set aside for the law, which is what the finding says should happen.

**Model.** The papers of the first sentence are taken as enclosed (`basicProofs`), in both norms, so that only the added requirement can differ.

**Priority.** A bylaw against its law: *lex superior* names the law and does not settle. Neither text yields.
-/

namespace BihLaw.Findings.Bih1936

open BihLaw

/-- An application to enter the Federation's citizenship of a child. -/
structure Child where
  /-- born after the BiH Constitution entered into force (law čl. 5 st. 1) -/
  bornAfterConstitution : Bool
  bornInFederation : Bool
  /-- at the birth one parent was a citizen of the Federation and the other of Republika Srpska -/
  oneParentEach : Bool
  /-- the papers of the first sentence of rulebook čl. 15 st. 1 tač. f are enclosed -/
  basicProofs : Bool
  /-- a certified statement of both parents that they agree -/
  bothConsent : Bool
  /-- the parent who had the child entered was then a citizen of the Federation -/
  enteredByFbihParent : Bool
  deriving DecidableEq, Repr

inductive Decision where
  | enter
  | refuse
  deriving DecidableEq, Repr

def law : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o državljanstvu Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 34/16", article := "čl. 5 st. 1 tač. f, čl. 39 st. 1" }

def rulebook : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Pravilnik o postupku, dokaznim sredstvima i načinu upisa državljanstva Federacije Bosne i Hercegovine u matičnu knjigu rođenih i matičnu knjigu državljana",
    gazette := "Službene novine Federacije BiH 85/16, 38/22, 26/25", article := "čl. 15 st. 1 tač. f, čl. 42 st. 1, čl. 44 st. 1" }

/-- The persons of law čl. 5 st. 1 tač. f, with the papers that prove it. -/
def Covered (c : Child) : Prop :=
  c.bornAfterConstitution = true ∧ c.bornInFederation = true ∧ c.oneParentEach = true ∧ c.basicProofs = true

/-- Law čl. 5 st. 1 tač. f and čl. 39 st. 1 (quoted above): the citizenship is entered. -/
def birthSuffices : Norm Child Decision :=
  { source := law
    enacted := 20160505
    scope := Covered
    deontic := .duty fun _ d => d = .enter }

/-- Rulebook čl. 15 st. 1 tač. f with čl. 42 st. 1 and čl. 44 st. 1 (quoted above): entered with the consent of both or on entry by the Federation's citizen, otherwise
refused. -/
def consentNeeded : Norm Child Decision :=
  { source := rulebook
    enacted := 20161029
    scope := Covered
    deontic := .duty fun c d => if c.bothConsent = true ∨ c.enteredByFbihParent = true then d = .enter else d = .refuse }

/-- Born in Zenica; the mother, a citizen of Republika Srpska, had the child entered and does not agree to the Federation's citizenship. -/
def witness : Child := ⟨true, true, true, true, false, false⟩

/-- The witness in words: a child is born in Zenica to a father with the Federation's citizenship and a mother with that of Republika Srpska. The mother has the child
entered; the parents do not agree on its entity citizenship. By the law the child has the Federation's citizenship from birth and the registrar enters it. By the rulebook
a paper is missing, and the registrar refuses. -/
theorem conflict : GenuineConflict birthSuffices consentNeeded := by
  refine ⟨witness, ⟨Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩,
    Norm.applies_of_no_exceptions rfl ⟨rfl, rfl, rfl, rfl⟩, ?_⟩,
    unsettled_of_rank_ne (by simp [birthSuffices, consentNeeded, law, rulebook]) (fun h => h) (fun h => h)⟩
  intro d ⟨h1, h2⟩
  have h1' : d = .enter := h1
  have h2' : d = .refuse := h2
  rw [h1'] at h2'
  exact Decision.noConfusion h2'

/-- Control: with the consent, or where the Federation's citizen had the child entered, the two agree. -/
theorem no_collision_otherwise (c : Child) (h : c.bothConsent = true ∨ c.enteredByFbihParent = true) :
    ¬ Collide birthSuffices consentNeeded c := by
  intro ⟨_, _, hc⟩
  refine hc .enter ⟨rfl, ?_⟩
  show (if c.bothConsent = true ∨ c.enteredByFbihParent = true then Decision.enter = .enter else Decision.enter = .refuse)
  rw [if_pos h]

end BihLaw.Findings.Bih1936
