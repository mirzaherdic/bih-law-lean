import BihLaw.Core
import BihLaw.Defeasible

/-!
# BIH-1211, cross-check (MH-1258)

Second formalization, written without reading `BihLaw.Findings.Bih1211` or the finding's explanation
(`docs/method/cross-check.md`), from the claim in MH-1258 and the text in `corpus/`.

**The texts** (one act, Zakon o obrazovanju odraslih of Kanton Sarajevo):

* čl. 47 st. 2: "Odraslo lice može steći kvalifikaciju ili njen dio, ključne ili stručne kompetencije, u skladu s utvrđenim
  standardom i u postupku za priznavanje prethodnog učenja kod javno priznatog Organizatora obrazovanja odraslih koji ima rješenje
  o registraciji iz člana 23. stav (4) ovog zakona."
* čl. 45 st. 4: "Kvalifikacija, u smislu ovog zakona, jeste formalno priznanje stečenih ključnih i stručnih kompetencija
  utvrđenih standardima, u skladu sa ovim zakonom i stiču se kroz sistem formalnog obrazovanja." 40/20 čl. 16 added the words
  from 'i stiču se'; čl. 47 was not changed.
* čl. 4: "Formalno obrazovanje je učenje usmjereno od strane nastavnika ili instruktora koje se stiče u obrazovnim ustanovama, a
  prema nastavnim planovima i programima odobrenim od nadležnih obrazovnih vlasti"; "Informalno učenje je neplanirano učenje";
  "Prethodno učenje … može biti bilo koje forme učenja, ali se najčešće odnosi na neformalno i informalno učenje".
* čl. 41 st. 3: competences from non-formal and informal learning are to be treated as those acquired by formal education.
  čl. 56 st. 6: what was so learned and validated may be recognised by a public document "o stečenim kompetencijama, odnosno
  stečenim kvalifikacijama".
* čl. 46 st. 1: the standard of a qualification covers standards of competences, "a stiču se formalnim i neformalnim obrazovanjem
  te informalnim učenjem" (added by 40/20 čl. 17).

**Readings.**

* 'Stiču se' in čl. 45 st. 4 is plural after the singular 'kvalifikacija'. It is read of qualifications, the term the paragraph
  defines. Read of the competences it would contradict čl. 46 st. 1, added by the same amending law.
* 'Stiču se kroz sistem formalnog obrazovanja' in a definition says how qualifications are acquired, without 'i' or 'između
  ostalog': it is exclusive. Read as one way among several, nothing collides (`primjer_bez_sukoba`).
* The recognition of prior learning is not itself formal education: it verifies what was learned (čl. 41 st. 2), is no programme
  of čl. 9 st. 2 or čl. 35, and its candidate is no attendee of a programme (čl. 54 st. 1). To be generous to čl. 45 st. 4,
  recognising what was learned *in* formal education is still counted as acquiring 'through the system of formal education'.
* The organiser and the procedure are how and where the adult acquires the qualification, so they are conditions of the
  permitted conduct, not of the situation. Both provisions answer one question for one group: how an adult acquires a qualification
  under this law. čl. 47 st. 2 also covers a part of a qualification and single competences, on which čl. 45 st. 4 says nothing;
  the situation type is therefore confined to a whole qualification, for both norms alike. The wider list does not make
  čl. 45 st. 4 a special rule: čl. 47 st. 2 names 'kvalifikaciju' itself, and giving way would strike that word out.
* čl. 2 st. 2 gives way to special laws, for the whole act; that condition stands in both norms. No clause orders the two.
-/

namespace BihLaw.Findings.Bih1211CrossCheck

open BihLaw

def zakon (article : String) : Source :=
  { jurisdiction := .canton "Sarajevo", rank := .law
    act := "Zakon o obrazovanju odraslih"
    gazette := "Službene novine Kantona Sarajevo 40/15, 40/20", article := article }

/-- A person who seeks a whole qualification. -/
structure Situation where
  godine : Nat
  zavrsenoOsnovno : Bool
  /-- completed education 'u redovnom ili vanrednom školovanju' -/
  zavrsenoSkolovanje : Bool
  /-- 's ciljem usavršavanja, specijalizacije i dopunjavanja znanja, vještina i sposobnosti' -/
  ciljUsavrsavanja : Bool
  /-- a standard of the qualification is laid down ('utvrđenim standardom', 'utvrđenih standardima') -/
  standardUtvrden : Bool
  /-- a special law regulates the matter otherwise (čl. 2 st. 2) -/
  posebniZakonDrugacije : Bool
  deriving Repr, DecidableEq

/-- Čl. 4: "Odrasla lica su lica starija od 15 godina koja nisu završila osnovno obrazovanje, odnosno lica starija od 18 godina
koja su završila obrazovanje u redovnom ili vanrednom školovanju, a s ciljem usavršavanja, specijalizacije i dopunjavanja znanja,
vještina i sposobnosti". -/
def Odrastao (s : Situation) : Prop :=
  (15 < s.godine ∧ s.zavrsenoOsnovno = false) ∨
    (18 < s.godine ∧ s.zavrsenoSkolovanje = true ∧ s.ciljUsavrsavanja = true)

/-- The forms of learning (čl. 4, 8). -/
inductive Ucenje where
  | formalno | neformalno | informalno | samousmjereno
  deriving Repr, DecidableEq

/-- The ways to a qualification. -/
inductive Put where
  /-- completing a programme of formal education (čl. 9 st. 2, čl. 35) -/
  | programFormalnog
  /-- the procedure recognising prior learning (čl. 41, čl. 47 st. 2) -/
  | priznavanjePrethodnog
  deriving Repr, DecidableEq

/-- How the person acquires the qualification. -/
structure Sticanje where
  put : Put
  /-- how the competences recognised were learned -/
  ucenje : Ucenje
  /-- 'javno priznati Organizator' (čl. 22) -/
  organizatorPriznat : Bool
  /-- the decision of čl. 23 st. 4 -/
  rjesenjeORegistraciji : Bool
  standardIspunjen : Bool
  deriving Repr, DecidableEq

/-- Where the act governs how a qualification is acquired: an adult, a laid-down standard, no special law otherwise. -/
def UredjujeZakon (s : Situation) : Prop :=
  Odrastao s ∧ s.standardUtvrden = true ∧ s.posebniZakonDrugacije = false

/-- Čl. 47 st. 2: an adult may acquire a qualification in the procedure recognising prior learning, of whatever form (čl. 4,
čl. 41 st. 3), at a publicly recognised organiser with the decision of čl. 23 st. 4, to the laid-down standard. -/
def priznavanje : Norm Situation Sticanje where
  source := zakon "čl. 47 st. 2"
  enacted := 20151023
  scope := UredjujeZakon
  deontic := .permission fun _ c => c.put = .priznavanjePrethodnog ∧ c.organizatorPriznat = true ∧
    c.rjesenjeORegistraciji = true ∧ c.standardIspunjen = true

/-- Čl. 45 st. 4: a qualification is acquired through the system of formal education, to the laid-down standard. The words were
written by 40/20, but the act is one, so no date orders the two (`enacted` is left out). -/
def formalniSistem : Norm Situation Sticanje where
  source := zakon "čl. 45 st. 4"
  scope := UredjujeZakon
  deontic := .duty fun _ c => (c.put = .programFormalnog ∨ c.ucenje = .formalno) ∧ c.standardIspunjen = true

/-- An adult of 30 with completed schooling, who wants a further qualification for which a standard is laid down. -/
def svjedok : Situation := ⟨30, true, true, true, true, false⟩

theorem svjedok_uredjen : UredjujeZakon svjedok :=
  ⟨Or.inr ⟨by decide, rfl, rfl⟩, rfl, rfl⟩

/-- The adult learned the trade at work (informal learning) and has it recognised as a qualification at a registered organiser.
Čl. 47 st. 2 allows it; čl. 45 st. 4 does not, since neither the learning nor the procedure is formal education. The provisions
stand in one act with the same conditions, so neither specialis nor posterior orders them. -/
theorem conflict : GenuineConflict priznavanje formalniSistem := by
  refine ⟨svjedok, ⟨⟨svjedok_uredjen, by simp [priznavanje]⟩, ⟨svjedok_uredjen, by simp [formalniSistem]⟩, ?_⟩,
    unsettled_within_act rfl rfl (fun _ => Iff.rfl) (fun _ => id) (fun _ => id) (fun _ => id) (fun _ => id)⟩
  refine ⟨⟨.priznavanjePrethodnog, .informalno, true, true, true⟩, ⟨rfl, rfl, rfl, rfl⟩, ?_⟩
  intro ⟨h, _⟩
  cases h with
  | inl h => cases h
  | inr h => cases h

/-- Čl. 45 st. 4 read as naming one way among others (the reading not taken): only the standard binds. -/
def formalniKaoPrimjer : Norm Situation Sticanje :=
  { formalniSistem with deontic := .duty fun _ c => c.standardIspunjen = true }

/-- Control: on that reading everything čl. 47 st. 2 allows is lawful. -/
theorem primjer_bez_sukoba : ¬ GenuineConflict priznavanje formalniKaoPrimjer := by
  intro ⟨_, hg⟩
  obtain ⟨_, hp, hn⟩ := hg.1.2.2
  exact hn hp.2.2.2

end BihLaw.Findings.Bih1211CrossCheck
