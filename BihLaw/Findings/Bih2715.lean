import BihLaw.Defeasible

/-!
# BIH-2715: a foreign citizen who applies for the governing board of a federal institution of social protection (FBiH decree 95/22 čl. 13 tač. a, čl. 22 st. 2 vs appointments law čl. 7 st. 1, čl. 10 st. 2)

Formalized in MH-3079. Decree: 95/22. Laws: appointments law (12/03, 34/03, 65/13); ZUSZ (64/22).

* Decree čl. 13: 'U pogledu ispunjavanja opštih uslova … kandidat mora dokazati sljedeće činjenice: a) da je državljanin Bosne i Hercegovine'.
* Decree čl. 22 st. 2: 'Komisija će isključiti iz dalje konkursne procedure kandidata za koga se … utvrdi da ne ispunjava opšte i posebne uslove za imenovanje'.
* Appointments law čl. 7 st. 1: 'Svi kandidati … dužni su da ispunjavaju sljedeće uvjete': over 18; not dismissed from the civil service in the three years before the publication; čl. IX.1 of the Constitution of BiH does
  not apply. Čl. 2 st. 1 tač. 1.4: the competition 'je otvorena za sve koji su kvalifikovani'.
* Appointments law čl. 10 st. 1, 2: the commission examines all applications received in time and draws up 'listu s užim izborom najboljih kandidata koji ispunjavaju kriterije za imenovanje'.
* ZUSZ čl. 47 st. 1: the general conditions are those 'utvrđene federalnim propisom o ministarskim, vladinim i drugim imenovanjima'; st. 2: degree, five years of work, knowledge; čl. 48: the bars. None names
  citizenship. Čl. 46 st. 2: one member from the legal representatives of the residents; čl. 3 tač. g: a parent or a guardian, again without citizenship.
* ZUSZ čl. 47 st. 3: the Government lays down 'Bliže uslove u pogledu postupka za dokazivanje ispunjenosti opštih i posebnih uslova … i potrebne dokumentacije'.

**What it rests on.** The law lists only the best, which the commission decides (`best`, hypothesis). And citizenship must not be a further standard under čl. 7 st. 2 of the appointments law ('standarde za izbor i
ocjenjivanje u smislu stepena obrazovanja, znanja, iskustva, poznavanja stranih jezika i drugog, što je … neophodno ili poželjno'). Taken: it is none. That paragraph gives the power to the responsible official, for
these institutions their founder, the Parliament (čl. 2 st. 1 tač. 1.6; ZUSZ čl. 4 st. 3), and for 'izbor prema kvalitetu'; the decree calls citizenship a general condition and rests on ZUSZ čl. 47 st. 3, which speaks
of proof. An inference: on the other reading nothing collides (`no_conflict_if_standard`).

**Priority.** A bylaw against a law of one legal order: never settled; the law prevails (`law_prevails`).
-/

namespace BihLaw.Findings.Bih2715

structure Candidate where
  citizen : Bool
  adult : Bool
  /-- Dismissed from the civil service as a disciplinary measure, in the period both texts bar (before the publication and before the application). -/
  dismissed : Bool
  /-- Čl. IX.1 of the Constitution of BiH applies to the person. -/
  barredByIX1 : Bool
  /-- The application is complete and in time. -/
  inOrder : Bool
  /-- The special conditions of ZUSZ čl. 47 st. 2 are met. -/
  special : Bool
  /-- One of the bars of ZUSZ čl. 48 exists. -/
  barredByZusz : Bool

inductive Outcome where
  | excluded
  | listed
  deriving DecidableEq, Repr

/-- The general conditions of the appointments law, čl. 7 st. 1. -/
def LawConditions (s : Candidate) : Prop :=
  s.adult = true ∧ s.dismissed = false ∧ s.barredByIX1 = false

def decree (article : String) : Source :=
  { jurisdiction := .fbih, rank := .bylaw,
    act := "Uredba o postupku dokazivanja ispunjenosti opštih i posebnih uslova za imenovanje u tijela uprave, nadzora i rukovodstva u federalnim ustanovama socijalne zaštite",
    gazette := "Službene novine Federacije BiH 95/22", article }

def appointments (article : String) : Source :=
  { jurisdiction := .fbih, rank := .law, act := "Zakon o ministarskim, vladinim i drugim imenovanjima Federacije Bosne i Hercegovine",
    gazette := "Službene novine Federacije BiH 12/03, 34/03, 65/13", article }

/-- 'Najboljih kandidata' (čl. 10 st. 2 of the appointments law): which of the candidates who meet the conditions are the best ones. -/
def best : OpenTerm Candidate :=
  { term := "najboljih kandidata", source := appointments "čl. 10 st. 2", decidedBy := "the selection commission",
    why := "the law names principles (čl. 3) and no measure or number; the commission weighs the candidates" }

/-- Decree čl. 22 st. 2 with čl. 13 tač. a to d (quoted above): an application in order, one of the decree's general conditions not met. -/
def exclude : Norm Candidate Outcome :=
  { source := decree "čl. 22 st. 2, čl. 13 tač. a"
    scope := fun s => s.inOrder = true ∧ ¬ (s.citizen = true ∧ LawConditions s)
    deontic := .duty fun _ c => c = .excluded }

/-- Appointments law čl. 10 st. 1, 2 with čl. 7 st. 1, and ZUSZ čl. 47 st. 1, 2 and čl. 48 (quoted above). `standard`: citizenship is a further standard of čl. 7 st. 2. -/
def shortlist (standard : Prop) : Norm Candidate Outcome :=
  { source := appointments "čl. 10 st. 2, čl. 7 st. 1"
    scope := fun s => s.inOrder = true ∧ LawConditions s ∧ s.special = true ∧ s.barredByZusz = false ∧ best.Holds s
    exceptions := [{ source := appointments "čl. 7 st. 2", holds := fun s => standard ∧ s.citizen = false }]
    deontic := .duty fun _ c => c = .listed }

def witness : Candidate :=
  { citizen := false, adult := true, dismissed := false, barredByIX1 := false, inOrder := true, special := true, barredByZusz := false }

theorem applies_exclude : exclude.applies witness :=
  Norm.applies_of_no_exceptions rfl ⟨rfl, fun h => Bool.noConfusion h.1⟩

theorem applies_shortlist (h : best.Holds witness) : (shortlist False).applies witness :=
  ⟨⟨rfl, ⟨rfl, rfl, rfl⟩, rfl, rfl, h⟩, fun e he hh => by rw [List.mem_singleton.mp he] at hh; exact hh.1⟩

/-- The witness in words: the parent of a resident, a foreign citizen with the degree and the work experience the law asks for, applies in time for the governing board and is otherwise among the best. The decree has the
commission exclude them for not being a citizen; the law has it put them on the list. -/
theorem conflict (h : best.Holds witness) : GenuineConflict exclude (shortlist False) :=
  ⟨witness, ⟨applies_exclude, applies_shortlist h, fun _ hc => Outcome.noConfusion (hc.1.symm.trans hc.2)⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- *Lex superior*: the law is the norm to apply. -/
theorem law_prevails (h : best.Holds witness) : Prevails (shortlist False) exclude witness :=
  (superior_beats_posterior (a := shortlist False) (b := exclude) rfl (by decide) (fun h => h) (fun h => h)
    (applies_shortlist h) applies_exclude).2

/-! ## Controls -/

/-- The reading not taken: citizenship is a standard the law lets be added. -/
theorem no_conflict_if_standard : ¬ GenuineConflict exclude (shortlist True) := by
  intro ⟨s, h, _⟩
  have hc : s.citizen = false := by
    cases hs : s.citizen with
    | false => rfl
    | true => exact absurd ⟨hs, h.2.1.1.2.1⟩ h.1.1.2
  exact h.2.1.2 _ (List.mem_singleton.mpr rfl) ⟨trivial, hc⟩

/-- Citizenship alone makes the difference: for a citizen nothing collides. -/
theorem no_conflict_for_citizen (s : Candidate) (hc : s.citizen = true) : ¬ GenuineConflictAt exclude (shortlist False) s :=
  fun h => h.1.1.1.2 ⟨hc, h.1.2.1.1.2.1⟩

end BihLaw.Findings.Bih2715
