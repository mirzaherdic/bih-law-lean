import BihLaw.Defeasible

/-!
# BIH-3087, cross-check (MH-2694): who elects the council of a city formed of several municipalities in Unsko-sanski kanton

Written from the articles, before the first module was opened.

* Zakon o lokalnoj samoupravi Unsko-sanskog kantona (Službeni glasnik USK 8/11) čl. 17: the representative body is the 'općinsko vijeće u općini, a
  gradsko vijeće u gradu (u daljnjem tekstu: vijeće)'. Čl. 18 st. 1: 'Članove vijeća biraju demokratskim putem birači na neposrednim i tajnim
  izborima na cijelom području općine/grada na način utvrđen zakonom.'
* Izborni zakon BiH čl. 13.10 st. 1: 'Članove gradskog vijeća, odnosno skupštine grada biraju općinska vijeća, odnosno skupštine općina koje
  sačinjavaju taj grad.' Čl. 13.12: within 15 days of the constitution of the municipal councils. Čl. 1.3: elections are direct 'osim ako
  ovim zakonom nije drugačije određeno', which čl. 13.10 does.

**Scope.** Čl. 13.10 presupposes municipalities that make up the city: here two or more. The canton's čl. 8 st. 2 knows such a city, and čl. 17
and 18 cover every city. Mostar has its own chapter (čl. 19.1, 'Izuzetno od odredaba poglavlja 13.') and lies in another canton.

**An exception**: čl. 13.14 st. 2 speaks of members of national minorities 'koji se neposredno biraju u … gradsko vijeće'. Their guaranteed seats
are taken out of čl. 13.10 (`no_collision_minority_seat`); the other seats are not touched.

**The weak point**: 'na način utvrđen zakonom' in čl. 18 st. 1. The words leave to the law the manner of the election; that the voters elect,
directly and in the whole city, the sentence says itself. If they left also the electing body to the election law nothing would collide
(`no_collision_if_left_to_election_law`), but 'birači na neposrednim … izborima' would then say nothing for these cities.
Ustav FBiH čl. VI.A st. 4 leaves the 'izborna procedura' of such a city's council to its statute; it orders neither way and takes no case out of čl. 13.10.
-/

namespace BihLaw.Findings.Bih3087CrossCheck

structure Case where
  /-- The unit lies in Unsko-sanski kanton. -/
  inUsk : Bool
  /-- It is a city, not a municipality. -/
  city : Bool
  /-- How many municipalities make it up. -/
  municipalities : Nat
  /-- The seat is one guaranteed to national minorities (election law čl. 13.14). -/
  minoritySeat : Bool

/-- Who elects the member of the council for the seat. -/
inductive Elector where
  | voters | municipalCouncils
  deriving DecidableEq

/-- USK čl. 18 st. 1 with čl. 17. Condition: a council of a municipality or a city of the canton. Content: the voters elect, directly. -/
def direct : Norm Case Elector :=
  { source :=
      { jurisdiction := .canton "Unsko-sanski", rank := .law, act := "Zakon o lokalnoj samoupravi Unsko-sanskog kantona"
        gazette := "Službeni glasnik Unsko-sanskog kantona 8/11", article := "čl. 18 st. 1 (with čl. 17)" }
    scope := fun s => s.inUsk = true
    deontic := .duty fun _ e => e = .voters }

def electionLaw (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Izborni zakon Bosne i Hercegovine"
    gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
    article := article }

/-- Election law čl. 13.10 st. 1. Condition: a city made up of municipalities (two or more). Exception: the guaranteed seats of čl. 13.14.
Content: the councils of those municipalities elect. -/
def indirect : Norm Case Elector :=
  { source := electionLaw "čl. 13.10 st. 1"
    scope := fun s => s.city = true ∧ 2 ≤ s.municipalities
    exceptions := [{ source := electionLaw "čl. 13.14 st. 2", holds := fun s => s.minoritySeat = true }]
    deontic := .duty fun _ e => e = .municipalCouncils }

theorem unsettled : ¬ Settled direct indirect ∧ ¬ Settled indirect direct :=
  unsettled_of_order_ne (by decide) (fun h => h) (fun h => h)

/-- An ordinary seat in the council of a city of two municipalities in Unsko-sanski kanton. -/
def witness : Case := ⟨true, true, 2, false⟩

/-- They collide for every ordinary seat in every such city. -/
theorem genuineAt (s : Case) (hk : s.inUsk = true) (hc : s.city = true) (hn : 2 ≤ s.municipalities) (hm : s.minoritySeat = false) :
    GenuineConflictAt direct indirect s := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl hk, ⟨⟨hc, hn⟩, ?_⟩, ?_⟩, unsettled⟩
  · intro e he
    cases he with
    | head => intro h; exact Bool.noConfusion (hm.symm.trans h)
    | tail _ h => cases h
  · intro e ⟨h1, h2⟩
    have h1 : e = .voters := h1
    have h2 : e = .municipalCouncils := h2
    rw [h1] at h2
    cases h2

/-- **BIH-3087.** The canton's law has the voters elect the members of the city council, the state's law the councils of the municipalities. -/
theorem conflict : GenuineConflict direct indirect :=
  ⟨witness, genuineAt witness rfl rfl (by decide) rfl⟩

/-- Control: the seats guaranteed to national minorities are filled by direct election in both laws. -/
theorem no_collision_minority_seat (s : Case) (h : s.minoritySeat = true) : ¬ Collide direct indirect s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-- Control: a municipality, and a city of one municipality, are outside čl. 13.10. -/
theorem no_collision_outside (s : Case) (h : s.city = false ∨ s.municipalities < 2) : ¬ Collide direct indirect s := by
  intro hc
  have h1 : s.city = true := hc.2.1.1.1
  have h2 : 2 ≤ s.municipalities := hc.2.1.1.2
  cases h with
  | inl h => exact Bool.noConfusion (h.symm.trans h1)
  | inr h => omega

/-- Reading not taken: 'na način utvrđen zakonom' leaves to the election law also who elects. The canton's sentence then binds to direct election
only where čl. 13.10 does not lay down another. -/
def directUnlessElectionLaw : Norm Case Elector :=
  { direct with
    exceptions := [{ source := electionLaw "čl. 13.10 st. 1", holds := fun s => s.city = true ∧ 2 ≤ s.municipalities }] }

theorem no_collision_if_left_to_election_law (s : Case) : ¬ Collide directUnlessElectionLaw indirect s :=
  fun hc => hc.1.2 _ (List.Mem.head _) hc.2.1.1

end BihLaw.Findings.Bih3087CrossCheck
