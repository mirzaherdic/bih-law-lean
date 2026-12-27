import BihLaw.Defeasible

/-!
# BIH-3371, second formalization (MH-2500)

Written from the claim and the articles alone. Čl. 11 st. 1 of the state law on foreigners forbids foreigners to found political
parties. The Covenant on Civil and Political Rights čl. 22 gives every person the freedom to associate with others, and the BiH
Constitution čl. II st. 4 secures the rights of the agreements in its Aneks I, the Covenant among them (tač. 7), to all persons in
BiH without discrimination.

Čl. 22 st. 2 lets a law restrict the freedom where that is necessary in a democratic society for one of the aims it lists. Whether
a ban on every foreigner is necessary is left to a court and is a hypothesis of the theorem. Two provisions a court would weigh:

* The European Convention čl. 16 lets the parties restrict the political activity of foreigners, but only as against its own
  čl. 10, 11 and 14 ("Nijedna od odredbi iz članova 10, 11. i 14. neće se tumačiti tako da sprječava …"). The Covenant has no such
  article, and čl. 53 of the Convention leaves rights secured by other agreements untouched. So the norm here is the Covenant's.
* The Covenant čl. 25 keeps the right to vote, to be elected and to take part in public affairs for citizens ("Svaki građanin").
  Čl. 22 says "Svako lice".
-/

namespace BihLaw.Findings.Bih3371CrossCheck

/-- A person wants to found a political party in BiH. -/
structure Situation where
  /-- "stranac je lice koje nije državljanin BiH" (Zakon o strancima čl. 6 tač. a; for dual citizens čl. 7 st. 2). -/
  foreigner : Bool
  /-- The person is in BiH ("svim licima u Bosni i Hercegovini", Ustav čl. II st. 4). -/
  inBiH : Bool
  /-- The person serves in the armed forces or the police (Covenant čl. 22 st. 2, second sentence). -/
  armedForcesOrPolice : Bool
  deriving Repr, DecidableEq

/-- What the person does. -/
structure Conduct where
  foundsParty : Bool
  /-- The founding meets the rules that bind every founder (number of founders, statute, registration). -/
  meetsCommonRules : Bool
  deriving Repr, DecidableEq

def lawSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Zakon o strancima"
    gazette := "Službeni glasnik BiH 88/15, 34/21, 63/23"
    article := "čl. 11 st. 1" }

def constitutionSource : Source :=
  { jurisdiction := .state, rank := .constitution, act := "Ustav Bosne i Hercegovine"
    gazette := "Aneks 4 Općeg okvirnog sporazuma za mir u Bosni i Hercegovini (14. 12. 1995.); Amandman I: Službeni glasnik BiH 25/09"
    article := "čl. II st. 4, Aneks I tač. 7" }

def covenantSource : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)"
    article := "čl. 22 st. 1, 2" }

/-- Is the ban, applied to this person, a restriction čl. 22 st. 2 admits? -/
def necessary : OpenTerm Situation :=
  { term := "potrebna u demokratskom društvu u interesu nacionalne sigurnosti, javne sigurnosti, javnog reda ili radi zaštite \
javnog zdravlja i morala ili prava i sloboda drugih lica"
    source := covenantSource
    decidedBy := "the court reviewing the refusal to register the party, the Constitutional Court of BiH, the Human Rights Committee"
    why := "necessity is a weighing of the aim against the freedom; the Covenant gives no measure for it" }

/-- Čl. 11 st. 1: "Strancima je zabranjeno osnivanje političkih stranaka." No exception: st. 2 allows foreigners to found
"udruženja", which are another kind of body. In force 25. 11. 2015 (published 17. 11. 2015; čl. 146, the eighth day). -/
def ban : Norm Situation Conduct :=
  { source := lawSource
    enacted := 20151125
    scope := fun s => s.foreigner = true
    deontic := .duty fun _ c => c.foundsParty = false }

/-- The restrictions of the Covenant čl. 22 st. 2: "Vršenje ovog prava može biti samo predmet ograničenja predviđenih zakonom a
koja su potrebna u demokratskom društvu …" (the ban is laid down by law, so only necessity is asked). -/
def admittedRestriction : Exception Situation :=
  { source := covenantSource
    holds := necessary.Holds }

/-- Same paragraph: "Ovaj član ne sprječava da se vršenje ovog prava od strane članova oružanih snaga i policije podvrgne zakonskim
ograničenjima." -/
def forces : Exception Situation :=
  { source := covenantSource
    holds := fun s => s.armedForcesOrPolice = true }

/-- Ustav čl. II st. 4: "Uživanje prava i sloboda, predviđenih u ovom članu ili u međunarodnim sporazumima navedenim u Aneksu I ovog
Ustava, osigurano je svim licima u Bosni i Hercegovini bez diskriminacije po bilo kojem osnovu kao što je … nacionalno ili
socijalno porijeklo, … ili drugi status." Aneks I tač. 7 names the Covenant, whose čl. 22 st. 1 says: "Svako lice ima pravo da se
slobodno udruži sa drugim licima". A political party is an association of persons, and st. 1 excepts none. -/
def freedom : Norm Situation Conduct :=
  { source := constitutionSource
    scope := fun s => s.inBiH = true
    exceptions := [admittedRestriction, forces]
    deontic := .permission fun _ c => c.foundsParty = true ∧ c.meetsCommonRules = true }

/-- A foreigner who has lived in BiH for many years with permanent residence, a civilian, wants to found with citizens a party that
works peacefully for local transport. -/
def witness : Situation :=
  { foreigner := true, inBiH := true, armedForcesOrPolice := false }

theorem freedom_applies (h : ¬ necessary.Holds witness) : freedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [freedom, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · intro hf; cases hf

/-- **BIH-3371.** If the ban is not necessary in a democratic society as against the resident of the witness situation, the
Constitution with the Covenant lets them found the party and čl. 11 st. 1 forbids it. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict ban freedom :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl rfl, freedom_applies h,
      ⟨true, true⟩, ⟨rfl, rfl⟩, fun hd => by cases hd⟩,
    unsettled_of_rank_ne (by decide) (fun h => h) (fun h => h)⟩

/-- The Constitution is the norm to apply. -/
theorem constitution_first : PrevailsBy .superior freedom ban :=
  ⟨Or.inl ⟨rfl, by decide⟩, fun h => h⟩

/-- Control: where the ban is necessary for this person, there is no conflict. -/
theorem no_conflict_if_necessary (s : Situation) (h : necessary.Holds s) : ¬ GenuineConflictAt ban freedom s :=
  not_genuine_of_defeated (Or.inr ⟨admittedRestriction, by simp [freedom], h⟩)

/-- Control: a citizen is not touched by čl. 11. -/
theorem no_conflict_for_citizen (s : Situation) (h : s.foreigner = false) : ¬ GenuineConflictAt ban freedom s := by
  intro hg
  have h' : s.foreigner = true := hg.1.1.1
  rw [h] at h'; cases h'

end BihLaw.Findings.Bih3371CrossCheck
