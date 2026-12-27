import BihLaw.Defeasible

/-!
# BIH-3382, second formalization (MH-2497)

Written from the claim and the articles alone: the law on public gatherings of the Tuzla Canton (1/12 with 11/15 applied by the project),
the European Convention, the Covenant on Civil and Political Rights and the Constitution of BiH.

The police must ban a peaceful gathering announced in a protected nature park unless its message is nature
protection. The same police must respect everyone's freedom of peaceful assembly, without distinction by opinion;
a restriction needs a listed aim and must be necessary in a democratic society. Neither treaty says when it is, nor when a
difference is discrimination: those are open terms, and the theorems hold if a court finds the ban, in the witness
situation, unnecessary or discriminatory.
-/

namespace BihLaw.Findings.Bih3382CrossCheck

inductive Place where
  | nationalPark
  | protectedNaturePark
  | elsewhere
  deriving Repr, DecidableEq

/-- An organiser has announced a gathering in the canton; the police decide on it. -/
structure Situation where
  /-- where it is to be held; otherwise a suitable public place -/
  place : Place
  /-- it is announced to the police, in time and in order -/
  announced : Bool
  /-- a peaceful gathering to express political, social or other convictions and interests -/
  peaceful : Bool
  /-- it aims at improving and popularising the protection of nature and the environment -/
  promotesNature : Bool
  /-- it marks a significant historic date -/
  marksHistoricDate : Bool
  /-- a gathering of a party or candidate governed by the Election Law of BiH -/
  underElectionLaw : Bool
  /-- a political activity of foreigners (Convention čl. 16) -/
  politicalActivityOfForeigners : Bool
  /-- BiH has derogated from the freedom in an emergency (Convention čl. 15, Covenant čl. 4) -/
  derogation : Bool
  /-- it is aimed at destroying the rights of others (Convention čl. 17, Covenant čl. 5) -/
  aimedAgainstRights : Bool
  deriving Repr, DecidableEq

/-- What the police decide. -/
inductive Decision where
  | ban
  | letItBeHeld
  deriving Repr, DecidableEq

def cantonal (article : String) : Source :=
  { jurisdiction := .canton "Tuzlanski", rank := .law, act := "Zakon o javnom okupljanju"
    gazette := "Službene novine Tuzlanskog kantona 1/12, 11/15", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

def covenant (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Međunarodni pakt o građanskim i političkim pravima"
    gazette := "Službeni list SFRJ – Međunarodni ugovori 7/71 (text read: UN Mission in Kosovo, Bosnian translation)"
    article }

/-- Is the ban necessary for an aim of Convention čl. 11 st. 2 here? The words are the translation's. -/
def necessary : OpenTerm Situation :=
  { term := "neohodan u demokratskom društvu"
    source := convention "čl. 11 st. 2"
    decidedBy := "the court deciding on the ban, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text names the aims but not when a restriction is necessary for them; that is weighed in each case" }

/-- Is it discrimination to choose between gatherings by what they are for? -/
def discriminatory : OpenTerm Situation :=
  { term := "bez diskriminacije"
    source := convention "čl. 14"
    decidedBy := "the court deciding on the ban, the Constitutional Court of BiH, the European Court of Human Rights"
    why := "the text lists the grounds, opinion among them, but not when a difference has a sufficient reason" }

/-- The same question under the Covenant. -/
def covenantNecessary : OpenTerm Situation :=
  { term := "potrebna u jednom demokratskom društvu"
    source := covenant "čl. 21"
    decidedBy := "the court deciding on the ban, the Constitutional Court of BiH"
    why := "the text names the aims but not when a restriction is necessary for them; that is weighed in each case" }

/-- The same question under the Covenant. -/
def covenantDistinction : OpenTerm Situation :=
  { term := "bez obzira naročito na … političko ili drugo mišljenje"
    source := covenant "čl. 2 st. 1"
    decidedBy := "the court deciding on the ban, the Constitutional Court of BiH"
    why := "whether a rule that looks at the aim of a gathering distinguishes by opinion without sufficient reason is not written" }

/-- Čl. 17: "Zabranit će se održavanje mirnog okupljanja, ako: … c) ako je prijavljeno održavanje mirnog okupljanja na prostorima
na kojima se, na temelju ovog zakona, ne smiju održati". Čl. 14: "Izuzetno od odredbe članka 13. ovog zakona, mirno okupljanje ne
smije se održati: … d) u zaštićenim parkovima prirode, osim mirnih okupljanja koja imaju za cilj unapređenje i popularizaciju
zaštite prirode i čovjekove okoline". The decision is the police's (čl. 18 st. 1). Čl. 8 st. 1: a peaceful gathering is an
organised one held "radi javnog nenasilnog izražavanja političkih, socijalnih i drugih uvjerenja i interesa". "Zabranit će se"
leaves no choice, and tač. d asks for no disturbance or damage. National parks are not named, and a historic date is no exception.
In force since 25. 2. 2012 (čl. 45; published 17. 2. 2012).
Exceptions:
* the aims the park rule itself leaves out;
* Čl. 12 st. 2: parties, coalitions and candidates "organiziraju i održavaju mirna okupljanja sukladno odredbama Izbornog zakona
  Bosne i Hercegovine". -/
def parkBan : Norm Situation Decision :=
  { source := cantonal "čl. 14 tač. d; čl. 17 tač. c"
    enacted := 20120225
    scope := fun s => s.place = .protectedNaturePark ∧ s.announced = true ∧ s.peaceful = true
    exceptions :=
    [ ⟨cantonal "čl. 14 tač. d", fun s => s.promotesNature = true⟩,
      ⟨cantonal "čl. 12 st. 2", fun s => s.underElectionLaw = true⟩ ]
    deontic := .duty fun _ d => d = .ban }

/-- Convention čl. 11 st. 1: "Svako ima pravo na slobodu mirnog okupljanja …". Čl. 14: its enjoyment "osigurava se bez
diskriminacije po bilo kojoj osnovi, kao što su … političko ili drugo mišljenje …". Ustav BiH čl. II st. 6: "svi sudovi, ustanove,
organi vlasti, te organi kojima posredno rukovode entiteti ili koji djeluju unutar entiteta … primjenjuju ljudska prava i osnovne
slobode na koje je ukazano u stavu 2", so the cantonal police too. St. 2: "Ovi akti imaju prioritet nad svim ostalim
zakonima" (`outranks`). Exceptions:
* čl. 11 st. 2: a restriction laid down by law and "neohodan u demokratskom društvu" for a listed aim (that a law lays it down is
  granted), if it does not discriminate (čl. 14);
* čl. 15 (emergency), čl. 16 (political activity of aliens), čl. 17 (abuse of rights). -/
def conventionFreedom : Norm Situation Decision :=
  { source := convention "čl. 11 st. 1, 2; čl. 14"
    scope := fun s => s.peaceful = true
    exceptions :=
    [ ⟨convention "čl. 11 st. 2; čl. 14", fun s => necessary.Holds s ∧ ¬ discriminatory.Holds s⟩,
      ⟨convention "čl. 15", fun s => s.derogation = true⟩,
      ⟨convention "čl. 16", fun s => s.politicalActivityOfForeigners = true⟩,
      ⟨convention "čl. 17", fun s => s.aimedAgainstRights = true⟩ ]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ d => d ≠ .ban }

/-- Covenant čl. 21: "Priznaje se pravo mirnog okupljanja. Vršenje ovog prava može samo da bude predmet ograničenja nametnutih u
skladu sa zakonom, a koja su potrebna u jednom demokratskom društvu u interesu nacionalne sigurnosti, javne sigurnosti, javnog reda
ili radi zaštite javnog zdravlja ili morala ili prava i sloboda drugih lica." Čl. 2 st. 1: the States "obavezuju se da poštuju i
garantiraju svim licima … prava priznata ovim paktom bez obzira naročito na … političko ili drugo mišljenje …". Čl. 4 (emergency)
and čl. 5 st. 1 (abuse) are exceptions; it has no rule like Convention čl. 16. Ustav BiH čl. II st. 2 gives priority to the
Convention only, so no `outranks` here. -/
def covenantFreedom : Norm Situation Decision :=
  { source := covenant "čl. 21; čl. 2 st. 1"
    scope := fun s => s.peaceful = true
    exceptions :=
    [ ⟨covenant "čl. 21; čl. 2 st. 1", fun s => covenantNecessary.Holds s ∧ ¬ covenantDistinction.Holds s⟩,
      ⟨covenant "čl. 4", fun s => s.derogation = true⟩,
      ⟨covenant "čl. 5 st. 1", fun s => s.aimedAgainstRights = true⟩ ]
    deontic := .duty fun _ d => d ≠ .ban }

/-- Thirty residents announce, in time and in order, a quiet hour with banners on a meadow by the car park of a protected
nature park, against the closing of a village school. No harm to nature, disorder or danger is in sight. The same people on
the same meadow with banners for nature protection would not be banned. -/
def witness : Situation :=
  { place := .protectedNaturePark, announced := true, peaceful := true, promotesNature := false
    marksHistoricDate := false, underElectionLaw := false, politicalActivityOfForeigners := false
    derogation := false, aimedAgainstRights := false }

theorem parkBan_applies : parkBan.applies witness := by
  refine ⟨⟨rfl, rfl, rfl⟩, ?_⟩
  intro e he
  simp only [parkBan, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl
  · intro h; cases h
  · intro h; cases h

theorem conventionFreedom_applies (h : ¬ necessary.Holds witness ∨ discriminatory.Holds witness) :
    conventionFreedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [conventionFreedom, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl | rfl
  · exact fun ⟨hn, hd⟩ => h.elim (fun h => h hn) (fun h => hd h)
  · intro h; cases h
  · intro h; cases h
  · intro h; cases h

theorem covenantFreedom_applies (h : ¬ covenantNecessary.Holds witness ∨ covenantDistinction.Holds witness) :
    covenantFreedom.applies witness := by
  refine ⟨rfl, ?_⟩
  intro e he
  simp only [covenantFreedom, List.mem_cons, List.mem_nil_iff, or_false] at he
  rcases he with rfl | rfl | rfl
  · exact fun ⟨hn, hd⟩ => h.elim (fun h => h hn) (fun h => hd h)
  · intro h; cases h
  · intro h; cases h

/-- **BIH-3382.** If banning the residents' gathering is not necessary in a democratic society, or discriminates, the police
must ban it (cantonal law) and must not (Convention). The Convention has priority, which does not reconcile the two. -/
theorem conflict (h : ¬ necessary.Holds witness ∨ discriminatory.Holds witness) :
    GenuineConflict parkBan conventionFreedom :=
  ⟨witness, ⟨parkBan_applies, conventionFreedom_applies h, fun _ hd => hd.2 hd.1⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The same against the Covenant, on its own two terms. -/
theorem conflict_covenant (h : ¬ covenantNecessary.Holds witness ∨ covenantDistinction.Holds witness) :
    GenuineConflict parkBan covenantFreedom :=
  ⟨witness, ⟨parkBan_applies, covenantFreedom_applies h, fun _ hd => hd.2 hd.1⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- Control: where the ban is necessary and does not discriminate, nothing collides. -/
theorem no_conflict_if_necessary (s : Situation) (hn : necessary.Holds s) (hd : ¬ discriminatory.Holds s) :
    ¬ GenuineConflictAt parkBan conventionFreedom s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, hn, hd⟩)

/-- Control: a gathering for nature protection is not banned by the park rule. -/
theorem no_conflict_if_for_nature (s : Situation) (h : s.promotesNature = true) :
    ¬ GenuineConflictAt parkBan conventionFreedom s :=
  not_genuine_of_defeated (Or.inl ⟨_, List.Mem.head _, h⟩)

end BihLaw.Findings.Bih3382CrossCheck
