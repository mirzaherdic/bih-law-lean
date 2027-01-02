import BihLaw.Defeasible

/-!
# BIH-4189, second formalization (MH-3940)

Written from the claim and the articles alone: the RS law on the register of persons convicted of sexual offences against
children (28/23) and the European Convention (the Court's Bosnian translation).

The law orders the ministry to keep the data of the register, the DNA profile among them, for ever: no review, no time limit and
no deletion on request. The Convention forbids a public authority to interfere with private life unless that is necessary in a
democratic society for one of the listed aims. The texts do not say when it is, so necessity is an open term and the theorem
holds if, for the person of the witness situation, keeping all the data is found unnecessary.
-/

namespace BihLaw.Findings.Bih4189CrossCheck

/-- The offence of the conviction, as čl. 3, 4 and 5 divide them. -/
inductive Offence where
  /-- trafficking in children (čl. 3 st. 1 tač. 1), listed by its article only -/
  | childTrafficking
  /-- a sexual offence against a child or minor: čl. 3 st. 1 tač. 2 to 11, st. 2 (law in force in BiH or another state), čl. 4
  (laws no longer in force), čl. 5 -/
  | sexualAgainstChild
  | other
  deriving Repr, DecidableEq

/-- The ministry holds data on a person in the register; what it may do with them today. -/
structure Situation where
  offence : Offence
  /-- "pravosnažno osuđena" -/
  finalConviction : Bool
  /-- "vode u kaznenoj evidenciji kod nadležnih organa Republike Srpske" (čl. 3, 4) -/
  inRsCriminalRecord : Bool
  /-- "u Republici Srpskoj imaju prijavljeno prebivalište, odnosno boravište" (čl. 5) -/
  residesInRs : Bool
  /-- years since the sentence was served -/
  yearsSinceSentence : Nat
  /-- the person has committed another such offence since -/
  repeated : Bool
  /-- BiH has derogated from čl. 8 in war or another public emergency (Convention čl. 15) -/
  derogation : Bool
  deriving Repr, DecidableEq

/-- What the ministry goes on keeping. -/
structure Conduct where
  /-- the data of čl. 6 st. 1 tač. 1 to 12 and 14 to 16: identity, judgment, employment, photographs, measures -/
  keepsRecord : Bool
  /-- čl. 6 st. 1 tač. 13: "DNK profil osuđenog" -/
  keepsDnaProfile : Bool
  deriving Repr, DecidableEq

def registerLaw (article : String) : Source :=
  { jurisdiction := .rs, rank := .law
    act := "Zakon o posebnom registru lica pravosnažno osuđenih za krivična djela seksualne zloupotrebe i iskorištavanja djece"
    gazette := "Službeni glasnik Republike Srpske 28/23", article }

def convention (article : String) : Source :=
  { jurisdiction := .state, rank := .law, act := "Konvencija za zaštitu ljudskih prava i osnovnih sloboda"
    gazette := "Službeni glasnik BiH 6/99 (text read: Council of Europe / European Court of Human Rights, Bosnian translation)"
    article }

/-- The persons entered in the register: čl. 3 and 4 by the criminal record kept in RS, čl. 5 (offences "protiv polnog
integriteta izvršena na štetu djece i maloljetnih lica") by residence. -/
def Registered (s : Situation) : Prop :=
  s.finalConviction = true ∧
    ((s.inRsCriminalRecord = true ∧ s.offence ≠ .other) ∨ (s.residesInRs = true ∧ s.offence = .sexualAgainstChild))

/-- Is it necessary for one of the aims of čl. 8 st. 2 to go on keeping all the data, the DNA profile included? -/
def necessary : OpenTerm Situation :=
  { term := "neophodna mjera u demokratskom društvu"
    source := convention "čl. 8 st. 2"
    decidedBy := "the court, in the end the Constitutional Court of BiH and the European Court of Human Rights"
    why := "the article lists the aims, the prevention of crime and the protection of others among them, and leaves the weighing \
to the court" }

/-- Čl. 7 st. 3: "Podaci iz Registra vode se trajno i ne brišu se." Čl. 6 st. 1: "U Registar se upisuju podaci …, i to: … 13) DNK
profil osuđenog". Čl. 7 st. 1 gives the register to the ministry. No exception: čl. 16 st. 3 ends after twenty years only the
duties of čl. 13, 14 and 15; čl. 7 st. 2 sends to the rules on the criminal record for how the register is kept, and there
too the conviction for an offence against a child's sexual integrity is not deleted (Krivični zakonik RS čl. 89 st. 5). -/
def keepForEver : Norm Situation Conduct :=
  { source := registerLaw "čl. 7 st. 3; čl. 6 st. 1 tač. 13"
    scope := Registered
    deontic := .duty fun _ c => c.keepsRecord = true ∧ c.keepsDnaProfile = true }

/-- Čl. 8 st. 1: "Svako ima pravo na poštivanje svog privatnog i porodičnog života, doma i prepiske." St. 2: "Javna vlast se ne
miješa u vršenje ovog prava, osim ako je takvo miješanje predviđeno zakonom i ako je to neophodna mjera u demokratskom društvu u
interesu … javne sigurnosti, … sprječavanja nereda ili sprječavanja zločina, … ili zaštite prava i sloboda drugih."
That a law provides for it is granted. That an authority's keeping of a person's judgment, photographs and DNA profile is
an interference is an inference: the article does not speak of data.
The duty is written at its weakest: where keeping all of it is not necessary, the authority may not keep all of it. It binds the
ministry directly and stands above the laws (Ustav BiH čl. II st. 2: "direktno primjenjuju", "imaju prioritet nad svim
ostalim zakonima"; st. 6: "organi … koji djeluju unutar entiteta"). -/
def privateLife : Norm Situation Conduct :=
  { source := convention "čl. 8 st. 1, 2"
    scope := fun _ => True
    exceptions :=
      [ ⟨convention "čl. 8 st. 2", necessary.Holds⟩,
        ⟨convention "čl. 15", fun s => s.derogation = true⟩ ]
    outranks := fun src => src.rank ≠ .constitution
    deontic := .duty fun _ c => ¬ (c.keepsRecord = true ∧ c.keepsDnaProfile = true) }

/-- Forty years ago the person was finally convicted, under a law since repealed (čl. 4), of an offence against a minor; they served
a short sentence and have committed nothing since. The duties of čl. 13 to 15 ended long ago. The ministry still has to keep
the whole entry with the DNA profile, and nobody may look at whether it is still needed. -/
def witness : Situation :=
  { offence := .sexualAgainstChild, finalConviction := true, inRsCriminalRecord := true, residesInRs := true
    yearsSinceSentence := 40, repeated := false, derogation := false }

theorem witness_registered : Registered witness := ⟨rfl, Or.inl ⟨rfl, by decide⟩⟩

theorem privateLife_applies (h : ¬ necessary.Holds witness) : privateLife.applies witness := by
  refine ⟨trivial, ?_⟩
  intro e he
  simp only [privateLife, List.mem_cons, List.not_mem_nil, or_false] at he
  rcases he with rfl | rfl
  · exact h
  · intro hd; cases hd

/-- **BIH-4189.** If keeping all the data on this person is not necessary in a democratic society, the law orders the ministry to
keep them and the Convention forbids it. -/
theorem conflict (h : ¬ necessary.Holds witness) : GenuineConflict keepForEver privateLife :=
  ⟨witness, ⟨Norm.applies_of_no_exceptions rfl witness_registered, privateLife_applies h, fun _ hc => hc.2 hc.1⟩,
    unsettled_of_order_ne (by intro h; cases h) (fun h => h) (fun h => h)⟩

/-- The Convention is the norm to apply; that does not settle the pair. -/
theorem convention_first : PrevailsBy .superior privateLife keepForEver :=
  ⟨Or.inr (Or.inr (by intro h; cases h)), fun h => h⟩

/-- Control: for a person whose data it is necessary to keep, nothing collides. -/
theorem no_conflict_if_necessary (s : Situation) (h : necessary.Holds s) : ¬ GenuineConflictAt keepForEver privateLife s :=
  not_genuine_of_defeated (Or.inr ⟨_, List.Mem.head _, h⟩)

/-- Control: a law that only let the ministry keep the data would leave room for the test: deleting honours both. -/
def mayKeep : Norm Situation Conduct := { keepForEver with deontic := .duty fun _ _ => True }

theorem no_conflict_if_discretion : ¬ GenuineConflict mayKeep privateLife :=
  fun ⟨_, hg⟩ => hg.1.2.2 ⟨false, false⟩ ⟨trivial, fun h => by cases h.1⟩

/-- Control: whoever is not in the register is not touched. -/
theorem no_conflict_if_not_registered (s : Situation) (h : ¬ Registered s) :
    ¬ GenuineConflictAt keepForEver privateLife s :=
  fun hg => h hg.1.1.1

end BihLaw.Findings.Bih4189CrossCheck
