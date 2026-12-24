import BihLaw.Defeasible

/-!
# BIH-1252, cross-check (MH-1261)

Second, independent formalization, written from the claim and the articles in `corpus/` before the first module was
opened (`docs/method/cross-check.md`). Acts, each read whole: Zakon o znanstvenoistraživačkoj djelatnosti (Narodne novine
Hercegbosanske županije 5/99); Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i
međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine (Službeni glasnik BiH 43/09); Uputstvo o metodološkim
okvirima i principima za izradu pravilnika o minimalnim uvjetima (Službeni glasnik BiH 17/15).

**Claim.** In Kanton 10 a natural person may do research on their own only with a scientific title; the state framework law
frees scientific work from restrictions and formal requirements, with listed exceptions.

## Readings

* *Cantonal čl. 9 st. 2* lets a natural person do research 'ako ima znanstveno zvanje': without the title it is not
  allowed. Čl. 8 confirms it (research is done by elected scientists and researchers). A research title (čl. 26) is not a
  scientific one (čl. 24), so čl. 9 st. 2 shuts out its holder too when they work on their own.
* *State čl. 4* frees 'znanstveni rad'. A title, given by election for four years (cantonal čl. 25, 29–32), is a formal
  requirement in the plain sense.
* *The exceptions of čl. 4* are those requirements 'koji proizlaze iz' standards and ethics in research, human rights,
  safety and the environment. Whether requiring a title follows from the standards of research is a judgment the text does
  not make: the title attests competence, yet standards 'u znanstvenoistraživačkom radu' may be read as those of the work
  and not of the person. It is an `OpenTerm`, and the conflict holds **if** the requirement does not follow from them.
* *Minimum conditions.* State čl. 12 has the cantons issue a rulebook on minimum conditions, also for 'bavljenje
  znanstvenoistraživačkim radom', in accordance with the minister's instructions. The instruction (17/15) speaks of
  registering research organizations only and sets nothing for a natural person. The cantonal title rule is a law of 1999,
  not such a rulebook, so čl. 12 does not carry it; but it shows that the state law does not think of research as free of
  every condition, which is a reason more to leave the term open.
* *Čl. 21 of the state law* leaves to the cantons 'pitanja koja nisu propisana ovim Zakonom'; restrictions on scientific
  work are regulated in čl. 4, so the state norm does not yield.
-/

namespace BihLaw.Findings.Bih1252CrossCheck

def zzd (article : String) : Source :=
  { jurisdiction := .canton "10", rank := .law, act := "Zakon o znanstvenoistraživačkoj djelatnosti",
    gazette := "Narodne novine Hercegbosanske županije 5/99", article }

def okvirni (article : String) : Source :=
  { jurisdiction := .state, rank := .law,
    act := "Okvirni zakon o osnovama znanstvenoistraživačke djelatnosti i koordinaciji unutarnje i međunarodne znanstvenoistraživačke suradnje Bosne i Hercegovine",
    gazette := "Službeni glasnik BiH 43/09", article }

/-- Titles of the cantonal law. -/
inductive Zvanje where
  /-- Čl. 24: znanstveni suradnik, viši znanstveni suradnik, znanstveni savjetnik. -/
  | znanstveno
  /-- Čl. 23 st. 1: docent, izvanredni or redoviti profesor, a scientist elected under another law. -/
  | nastavno
  /-- Čl. 26: stručni suradnik, asistent, viši asistent, istraživač-suradnik. -/
  | istrazivacko
  | nema
  deriving DecidableEq, Repr

/-- Someone and the research they would do in Kanton 10. -/
structure Istrazivanje where
  uKantonu10 : Bool
  fizickaOsoba : Bool
  /-- 'Samostalno osobnim radom, odnosno osobnim radom i sredstvima u vlasništvu građana' (čl. 9 st. 2). -/
  samostalnoOsobnimRadom : Bool
  /-- Research work in the sense of cantonal čl. 3 and state čl. 2. -/
  znanstveniRad : Bool
  zvanje : Zvanje

/-- Conduct: the person does the research or does not. -/
inductive Postupak where
  | istrazuje
  | neIstrazuje
  deriving DecidableEq, Repr

/-- Cantonal čl. 9 st. 2: "Znanstvenoistraživačkim radom može se baviti i fizička osoba samostalno osobnim radom, odnosno
osobnim radom i sredstvima u vlasništvu građana, ako ima znanstveno zvanje." A teaching title is read in the person's
favour, as a scientist's (čl. 23 st. 1). -/
def samoSaZvanjem : Norm Istrazivanje Postupak :=
  { source := zzd "čl. 9 st. 2", enacted := 19990518,
    scope := fun s => s.uKantonu10 = true ∧ s.fizickaOsoba = true ∧ s.samostalnoOsobnimRadom = true ∧
      s.znanstveniRad = true,
    deontic := .duty fun s p => p = .istrazuje → s.zvanje = .znanstveno ∨ s.zvanje = .nastavno }

/-- The exceptions of state čl. 4, asked of the requirement of a title for the research in question. -/
def proizlaziIzStandarda : OpenTerm Istrazivanje :=
  { term := "koji proizlaze iz poštovanja standarda i etičnosti u znanstvenoistraživačkom radu",
    source := okvirni "čl. 4",
    decidedBy := "the authority that applies the cantonal law (the Ministry in its supervision, čl. 42) and the court",
    why := "The law does not say which standards it means, nor whether they concern the work alone or also the qualification of the person who does it." }

/-- State čl. 4: "Znanstveni rad ne podliježe nikakvim ograničenjima ili formalnim zahtjevima, osim onih koji proizlaze iz
poštovanja standarda i etičnosti u znanstvenoistraživačkom radu, zaštite ljudskih prava, zaštiti osobne i opće sigurnosti
na radu, te zaštiti okoliša." The requirement of a title has no link to human rights, safety at work or the environment;
standards and ethics are the open exception. -/
def slobodaZnanstvenogRada : Norm Istrazivanje Postupak :=
  { source := okvirni "čl. 4", enacted := 20090610,
    scope := fun s => s.znanstveniRad = true,
    exceptions := [{ source := okvirni "čl. 4", holds := fun s => proizlaziIzStandarda.Holds s }],
    deontic := .permission fun _ _ => True }

/-- A natural person in Kanton 10 without any title who does research on their own, with their own work. -/
def witness : Istrazivanje :=
  { uKantonu10 := true, fizickaOsoba := true, samostalnoOsobnimRadom := true, znanstveniRad := true, zvanje := .nema }

theorem unsettled : ¬ Settled samoSaZvanjem slobodaZnanstvenogRada ∧ ¬ Settled slobodaZnanstvenogRada samoSaZvanjem :=
  unsettled_of_order_ne (by simp [samoSaZvanjem, slobodaZnanstvenogRada, zzd, okvirni]) (fun h => h) (fun h => h)

/-- In `witness` the state law leaves the person free to do the research and the cantonal law does not allow it without a
title, **if** requiring the title does not follow from the standards and ethics of research. -/
theorem conflict (h : ¬ proizlaziIzStandarda.Holds witness) : GenuineConflict samoSaZvanjem slobodaZnanstvenogRada := by
  refine ⟨witness, ⟨⟨?_, ?_⟩, ⟨?_, ?_⟩, .istrazuje, trivial, ?_⟩, unsettled⟩
  · simp [samoSaZvanjem, witness]
  · simp [samoSaZvanjem]
  · simp [slobodaZnanstvenogRada, witness]
  · simpa [slobodaZnanstvenogRada] using h
  · intro hd
    simpa [witness] using hd rfl

/-- Control: if the requirement does follow from the standards, the exception of čl. 4 covers it and nothing collides. -/
theorem bez_sukoba_ako_je_standard (s : Istrazivanje) (h : proizlaziIzStandarda.Holds s) :
    ¬ Collide samoSaZvanjem slobodaZnanstvenogRada s :=
  not_collide_of_defeated_right ⟨_, List.Mem.head _, h⟩

/-! ## Added after the comparison with the first module -/

/-- The other reading of state čl. 12 st. 2, which the first module states too: by ordering the cantons to issue rules on minimum
conditions for 'bavljenje znanstvenoistraživačkim radom' the framework accepts the conditions of access a canton sets. For it
speaks also čl. 13 st. 5, "Sve pravne i fizičke osobe registrirane za obavljanje znanstvenih djelatnosti": the framework expects
natural persons to be registered, so to meet some requirement first. -/
def slobodaUzUvjeteKantona : Norm Istrazivanje Postupak :=
  { slobodaZnanstvenogRada with
    exceptions := { source := okvirni "čl. 12 st. 2", holds := fun s => s.uKantonu10 = true } ::
      slobodaZnanstvenogRada.exceptions }

/-- On that reading nothing collides. The text does not decide between the two, so the finding is not certified. -/
theorem bez_sukoba_ako_kanton_uredjuje_uvjete (s : Istrazivanje) : ¬ Collide samoSaZvanjem slobodaUzUvjeteKantona s :=
  fun h => not_collide_of_defeated_right ⟨_, List.Mem.head _, h.1.1.1⟩ h

end BihLaw.Findings.Bih1252CrossCheck
