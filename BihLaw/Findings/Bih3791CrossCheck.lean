import BihLaw.Defeasible

/-!
# BIH-3791, blind cross-check (MH-2561)

Independent second formalization, from the claim and the corpus text only. A party tells the police thirty hours before that it will hold an
election rally on a square in Brčko. The state election law (čl. 7.1b, added by 24/24 čl. 77) asks for 24 hours; the District's law on peaceful
assembly for five days, exceptionally 48 hours, and fines the organiser. Unlike the law of Republika Srpska it does not ban a rally for late
notice (čl. 15).
-/

namespace BihLaw.Findings.Bih3791CrossCheck

structure Situation where
  /-- the organiser is a party, coalition, list of independent candidates or independent candidate standing in the election -/
  politicalSubject : Bool
  /-- a public gathering to win the support of voters (čl. 7.1b st. 1 tač. b) -/
  electionRally : Bool
  /-- within the campaign (čl. 1.1a tač. 7) -/
  inCampaign : Bool
  inBrcko : Bool
  /-- 'namjerno i privremeno okupljanje lica na javnom mjestu … radi izražavanja zajedničkog mišljenja i prenošenja zajedničkih poruka i stavova'
  (Brčko čl. 2 tač. a) -/
  peacefulAssembly : Bool
  /-- 'neposredan odgovor na određeni događaj u društvu' (Brčko čl. 2 tač. e) -/
  spontaneous : Bool
  /-- held in a closed space (Brčko čl. 12 st. 1 tač. b) -/
  indoors : Bool
  /-- reasons the organiser could not foresee (Brčko čl. 2 tač. f, 'naročito opravdani razlozi') kept them from the time of five days -/
  unforeseen : Bool

/-- What the organiser does. -/
structure Conduct where
  /-- hours between the notice to the police and the start; 0 without notice -/
  noticeHours : Nat
  held : Bool
  deriving DecidableEq

/-- Izborni zakon čl. 7.1b st. 1: the political subjects 'imaju pravo: … b) organizirati i održavati javne skupove na kojima mogu slobodno iznositi
svoje stavove kako bi stekli podršku birača'; st. 2: 'Za javni skup iz tačke b) prethodnog stava nije potrebno odobrenje nadležnog organa, s tim
što je organizator dužan dvadeset i četiri (24) sata prije održavanja takvog skupa o tome obavijestiti organ nadležan za održavanje javnog reda i
mira.' A right with its one condition. Čl. 7.1a gives it 'na teritoriji cijele Bosne i Hercegovine'; the laws of BiH apply directly in the District
(Statut čl. 1 st. 4). -/
def mayHold : Norm Situation Conduct where
  source :=
    { jurisdiction := .state, rank := .law
      act := "Izborni zakon Bosne i Hercegovine"
      gazette := "Službeni glasnik BiH 23/01, 7/02, 9/02, 20/02, 25/02, 4/04, 20/04, 25/05, 52/05, 65/05, 77/05, 11/06, 24/06, 32/07, 33/08, 37/08, 32/10, 18/13, 7/14, 31/16, 41/20, 38/22, 51/22, 67/22, 24/24"
      article := "čl. 7.1b st. 1 tač. b, st. 2" }
  scope s := s.politicalSubject = true ∧ s.electionRally = true ∧ s.inCampaign = true
  deontic := .permission fun _ c => c.held = true ∧ 24 ≤ c.noticeHours

/-- The Brčko law, at the article given. -/
def assemblyLaw (article : String) : Source :=
  { jurisdiction := .brcko, rank := .law
    act := "Zakon o mirnom okupljanju"
    gazette := "Službeni glasnik Brčko distrikta BiH 29/20"
    article }

/-- Brčko Zakon o mirnom okupljanju čl. 11 st. 1: 'Organizator mirnog okupljanja dostavlja Policiji obavještenje … najkasnije pet dana prije
održavanja mirnog okupljanja'; st. 3: 'Izuzetno … najkasnije 48 sati prije održavanja … kada organizator … iz naročito opravdanih razloga
obavještenje nije mogao dostaviti u roku'. Čl. 29 st. 1 tač. a, st. 2 and 3: a fine for the organiser who 'ne dostavi Policiji obavještenje … u
skladu s članom 11 stavom 1'. So holding a rally without notice in time is unlawful. Exceptions, čl. 12 st. 1 tač. a and b: a spontaneous
gathering, and gatherings of registered parties in a closed space. -/
def mustNotify : Norm Situation Conduct where
  source := assemblyLaw "čl. 11 st. 1 i 3, čl. 29 st. 1 tač. a"
  scope s := s.inBrcko = true ∧ s.peacefulAssembly = true
  exceptions :=
    [{ source := assemblyLaw "čl. 12 st. 1 tač. a", holds := fun s => s.spontaneous = true },
     { source := assemblyLaw "čl. 12 st. 1 tač. b", holds := fun s => s.indoors = true }]
  deontic := .duty fun s c => c.held = true → 120 ≤ c.noticeHours ∨ (s.unforeseen = true ∧ 48 ≤ c.noticeHours)

/-- A certified party holds a planned campaign rally on the town square; whether something unforeseen delayed the notice is left open. -/
def witness (unforeseen : Bool) : Situation :=
  { politicalSubject := true, electionRally := true, inCampaign := true, inBrcko := true, peacefulAssembly := true,
    spontaneous := false, indoors := false, unforeseen }

/-- Norms of two legal orders with no clause between them. -/
theorem unsettled : ¬ Settled mayHold mustNotify ∧ ¬ Settled mustNotify mayHold :=
  unsettled_of_order_ne (by simp [mayHold, mustNotify, assemblyLaw]) (fun h => h) (fun h => h)

/-- Notice thirty hours before, with or without unforeseen reasons. -/
theorem late_in_every_case (u : Bool) : GenuineConflictAt mayHold mustNotify (witness u) := by
  refine ⟨⟨Norm.applies_of_no_exceptions rfl ?_, ⟨?_, ?_⟩, ⟨30, true⟩, ?_, ?_⟩, unsettled⟩
  · simp [mayHold, witness]
  · simp [mustNotify, witness]
  · simp [mustNotify, witness]
  · simp
  · simp

/-- The rally is an election rally (čl. 7.1b) and an organised peaceful assembly in the open (Brčko čl. 2, 6). Held after thirty hours' notice it
is a right under the state law and a misdemeanour under the law of the District. -/
theorem conflict : GenuineConflict mayHold mustNotify := ⟨witness false, late_in_every_case false⟩

/-- Čl. 7.1b st. 2 read as a duty of notice only, which leaves room for longer times in other laws. -/
def onlyDuty : Norm Situation Conduct :=
  { mayHold with deontic := .duty fun _ c => c.held = true → 24 ≤ c.noticeHours }

/-- Control: then nothing collides, for notice five days before honours both. The paragraph states the notice as the one condition of a right that
needs no approval, so the finding does not take this reading. -/
theorem no_collision_if_only_duty : ¬ GenuineConflict onlyDuty mustNotify := by
  intro ⟨s, ⟨_, _, h⟩, _⟩
  exact h ⟨120, true⟩ ⟨fun _ => by simp, fun _ => Or.inl (by simp)⟩

/-- Control: a party meeting in a closed space, or a spontaneous gathering, needs no notice in Brčko, and nothing collides. -/
theorem no_collision_if_exempt (s : Situation) (h : s.spontaneous = true ∨ s.indoors = true) :
    ¬ GenuineConflictAt mayHold mustNotify s := by
  refine not_genuine_of_defeated (Or.inr ?_)
  rcases h with h | h
  · exact ⟨_, List.mem_cons_self .., h⟩
  · exact ⟨_, List.mem_cons_of_mem _ (List.mem_singleton.2 rfl), h⟩

end BihLaw.Findings.Bih3791CrossCheck
