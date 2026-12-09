-- Documentation for TwoFaceEquivalence.m2 (2-face inequivalent FRSTs)

doc ///
  Key
    findTwoFaceInequivalentFRSTs
    (findTwoFaceInequivalentFRSTs, ReflexivePolytope)
    [findTwoFaceInequivalentFRSTs, Automorphisms]
  Headline
    one fine regular star triangulation for each 2-face equivalence class
  Usage
    Ts = findTwoFaceInequivalentFRSTs Q
  Inputs
    Q:ReflexivePolytope
      of dimension 4
    Automorphisms => Boolean
      if true, return only one triangulation for each orbit of the classes under the
      automorphism group of {\tt Q} (see @TO (automorphismsAsPermutations, ReflexivePolytope)@).
      The default is false
  Outputs
    Ts:List
      of @TO "Triangulations::Triangulation"@s, fine regular star triangulations of the rays
      of {\tt Q} (and the origin), in the same form as @TO (findAllFRSTs, ReflexivePolytope)@
      returns them: fans on the columns of the matrix whose columns are @TO (rays, ReflexivePolytope)@.
      There is one for each 2-face equivalence class, and the list is sorted
  Description
    Text
      Two FRSTs of {\tt Q} are 2-face equivalent if they restrict to the same triangulation
      on each 2-dimensional face of {\tt Q}.  The Calabi-Yau hypersurfaces in the toric
      varieties of 2-face equivalent FRSTs have the same triple intersection numbers and second
      Chern class, so by a theorem of Wall they are diffeomorphic, and for many purposes one
      FRST in each class is enough.  There are often far fewer classes than FRSTs, and the
      number of FRSTs grows so fast with $h^{1,1}$ that @TO (findAllFRSTs, ReflexivePolytope)@
      is out of reach beyond $h^{1,1}$ about 7.
    Text
      This function finds one FRST in each class without computing all the FRSTs, by
      N. MacFadden's algorithm (arXiv:2309.10855, also implemented in CYTools as
      {\tt ntfe_frsts}).  Every ray of {\tt Q} lies on a 2-face, so a class is given by a choice
      of one fine regular triangulation (FRT) for each 2-face.  Such a choice comes from an FRST
      if and only if there are heights on the rays inducing all the chosen FRTs: a system of
      strict linear inequalities, one for each pair of adjacent triangles.  A depth first
      search over the 2-faces with more than one FRT keeps only the partial choices whose
      inequalities have a solution (found by linear programming), and for each complete choice,
      the FRST is the star triangulation given by the solution.  Which FRST of a class is
      returned can depend on random choices.
    Text
      For a small example, we compare with all the FRSTs, sorted into classes by
      @TO partitionFRSTsByDFaceEquivalence@.
    Example
      Q = reflexivePolytope {{-1,-1,-1,1},{-1,-1,-1,2},{-1,-1,2,-1},{-1,2,-1,1},{1,-1,2,-2},{1,2,-1,0}};
      hh^(1,1) Q
      Ts = findTwoFaceInequivalentFRSTs Q;
      #Ts
      #findAllFRSTs Q
      H = partitionFRSTsByDFaceEquivalence(2, Q, Automorphisms => false);
      assert(#keys H == #Ts)
      #findTwoFaceInequivalentFRSTs(Q, Automorphisms => true)
    Text
      The next example is the one in the CYTools documentation of {\tt ntfe_frsts}.  It has
      7111 FRSTs (not computed here), in 30 classes, and 12 up to automorphisms.
    Example
      Q = reflexivePolytope {{1,-1,-2,1},{1,-1,0,-1},{-1,0,1,1},{-1,2,1,-1},{1,0,0,0},
          {-1,0,0,0},{0,0,0,1},{0,0,1,0},{0,1,0,0},{0,1,1,-1}};
      elapsedTime Ts = findTwoFaceInequivalentFRSTs Q;
      #Ts
      #findTwoFaceInequivalentFRSTs(Q, Automorphisms => true)
      T = first Ts;
      assert(isFine T and isRegularTriangulation T and refinesFaceFan T)
    Text
      The list for {\tt Automorphisms => false} is cached in {\tt Q}.
  Caveat
    Only triangulations of the rays of {\tt Q} are considered (the lattice points interior to
    facets are not used), and only star triangulations (FRSTs); the fans which do not refine
    the face fan of {\tt Q} (@TO (findAllFRVTs, ReflexivePolytope)@) are not considered.
    Gives an error if {\tt Q} is not 4-dimensional.
  SeeAlso
    (findAllFRSTs, ReflexivePolytope)
    (findOneFRST, ReflexivePolytope)
    partitionFRSTsByDFaceEquivalence
    (automorphismsAsPermutations, ReflexivePolytope)
///
