--------------------------------------------------
-- Intersection numbers on Calabi-Yau varieties --
--------------------------------------------------

doc ///
  Key
    "working with intersection numbers and intersection rings"
  Headline
    facilities in StringTorics for intersection numbers
  Description
    Text
      Given a @TO CalabiYauInToric@ $X$, a Calabi-Yau 3-fold hypersurface in a
      simplicial toric 4-fold, we can compute triple intersection numbers
      of divisors on $X$.  These intersection numbers, together with
      the second Chern class $c_2(X)$, determine the intersection ring of $X$.
    Text
      @SUBSECTION "Intersection numbers"@
    Text
      @UL {
          TO (intersectionNumbers, CalabiYauInToric),
          TO (toricIntersectionNumbers, CalabiYauInToric)
      }@
    Text
      @SUBSECTION "Intersection forms and c2"@
    Text
      @UL {
          TO (cubicForm, CalabiYauInToric),
          TO (c2, CalabiYauInToric),
          TO (c2Form, CalabiYauInToric)
      }@
    Text
      Both @TO (intersectionNumbers, CalabiYauInToric)@ and @TO (c2, CalabiYauInToric)@
      have the option {\tt Strategy => "Schubert2"}: a slower, independent computation in
      the intersection ring of the abstract variety of $X$ ({\tt Schubert2}), useful as a
      check.
    Text
      @SUBSECTION "Mori cone"@
    Text
      @UL {
          TO (toricMoriCone, CalabiYauInToric),
          TO (toricMoriConeCap, CalabiYauInToric)
      }@
  SeeAlso
    "creating and using Batyrev Calabi-Yau hypersurfaces"
///

doc ///
  Key
    intersectionNumbers
    (intersectionNumbers, CalabiYauInToric)
    [intersectionNumbers, Strategy]
  Headline
    triple intersection numbers of a Calabi-Yau 3-fold in the Picard basis
  Usage
    L = intersectionNumbers X
  Inputs
    X:CalabiYauInToric
    Strategy => String
      either {\tt "Toric"} (the default) or {\tt "Schubert2"}, see below
  Outputs
    L:List
      of pairs $\{i,j,k\} \Rightarrow n$, where $0 \le i \le j \le k$ are indices
      into the Picard basis and $n$ is the triple intersection number
  Description
    Text
      Returns the non-zero triple intersection numbers $D_i \cdot D_j \cdot D_k$
      of divisors on $X$, expressed in the Picard basis given by @TO basisIndices@.
      Only non-zero entries are returned.

      These are the intersection numbers in the basis for the Picard group, not the
      full toric intersection numbers (see @TO (toricIntersectionNumbers, CalabiYauInToric)@).
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      Xs = findAllCYs(Q, PicardRing => R)
      intersectionNumbers Xs#0
    Text
      With {\tt Strategy => "Schubert2"}, the intersection numbers are computed instead as
      integrals in the intersection ring of the abstract variety of $X$ (from {\tt Schubert2}).
      This is slower (much slower when $h^{1,1}$ is large), and the result is not cached, but it
      does not share code with the default method, so it is useful as a check.
    Example
      assert(intersectionNumbers Xs#0 === intersectionNumbers(Xs#0, Strategy => "Schubert2"))
  Caveat
    {\tt Strategy => "Schubert2"} is only implemented for favorable polytopes.
  SeeAlso
    cubicForm
    toricIntersectionNumbers
    basisIndices
///

doc ///
  Key
    toricIntersectionNumbers
    (toricIntersectionNumbers, CalabiYauInToric)
  Headline
    triple intersection numbers using all toric divisors
  Usage
    L = toricIntersectionNumbers X
  Inputs
    X:CalabiYauInToric
  Outputs
    L:List
      of pairs $\{i,j,k\} \Rightarrow n$, where $i,j,k$ are indices into @TT "rays Q"@
      and $n$ is the triple intersection number
  Description
    Text
      Returns the non-zero triple intersection numbers $D_i \cdot D_j \cdot D_k$
      of toric divisors on $X$, using indices into the full set of rays of the
      underlying reflexive polytope, not just the Picard basis.

      Compare with @TO (intersectionNumbers, CalabiYauInToric)@, which returns
      the intersection numbers in the Picard basis.
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      X = makeCY(Q, PicardRing => R, ID => 0)
      toricIntersectionNumbers X
  SeeAlso
    intersectionNumbers
    cubicForm
    (toricIntersectionNumbers, Triangulation, List)
///

doc ///
  Key
    (toricIntersectionNumbers, Triangulation, List)
    (toricIntersectionNumbers, NormalToricVariety, List)
  Headline
    intersection numbers of toric divisors on a complete simplicial toric variety
  Usage
    L = toricIntersectionNumbers(T, Es)
  Inputs
    T:
      a @TO "Triangulations::Triangulation"@ that is a complete simplicial fan ({\tt matrix T} is the
      $d \times n$ matrix whose columns are the rays $v_0, \ldots, v_{n-1}$, and {\tt max T} the
      maximal cones, each a list of $d$ indices), or a complete simplicial
      @TO "NormalToricVarieties::NormalToricVariety"@ (its rays and maximal cones are used)
    Es:List
      of $r \le d$ divisors $E_1, \ldots, E_r$, each a list of $n$ coefficients (of the toric
      divisors $D_0, \ldots, D_{n-1}$), or, if $T$ is a toric variety, a
      @TO "NormalToricVarieties::ToricDivisor"@
  Outputs
    L:List
      of the nonzero numbers $\int D_{i_1} \cdots D_{i_k} E_1 \cdots E_r$, $k = d - r$, as
      pairs $\{i_1, \ldots, i_k\} \Rightarrow q$ with $i_1 \le \cdots \le i_k$, sorted; $q$ is an integer
      if it is one, otherwise a rational number
  Description
    Text
      With {\tt Es = \{\}} these are the top intersection numbers
      $\int D_{i_1} \cdots D_{i_d}$ of the toric variety.  Given divisors $E_1, \ldots, E_r$, they are
      the intersection numbers of the restrictions of the $D_i$ to a complete intersection $Y$ of
      divisors in the classes $E_1, \ldots, E_r$ (by the projection formula).  For example, with the
      single divisor $-K = \sum_i D_i$ (the list $\{1, \ldots, 1\}$), these are the triple intersection
      numbers on an anticanonical hypersurface of a 4-dimensional toric variety.

      They are computed from the fan, without the intersection ring: a product of the rays of a
      maximal cone $\sigma$ is $1/|\det v_\sigma|$, a product whose support is not a cone is 0, and
      a repeated divisor is replaced using a linear relation $\sum_j \langle m, v_j \rangle D_j = 0$
      that vanishes on the other rays of a maximal cone containing the support (see Cox, Little,
      Schenck, {\em Toric Varieties}, Section 12.5).  The numbers are rational in general, as for
      weighted projective spaces.
    Example
      V = weightedProjectiveSpace {1,1,2}
      toricIntersectionNumbers(V, {})
      toricIntersectionNumbers(V, {-toricDivisor V})
    Text
      For a Calabi-Yau hypersurface $X$, given by a fine regular star triangulation of the rays of a
      reflexive polytope, this gives the same numbers as @TO (toricIntersectionNumbers, CalabiYauInToric)@
      (which uses that only the cones in 2-faces of the polytope contribute), and works for any
      complete simplicial fan on these rays.
    Example
      Q = reflexivePolytope {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},{-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}};
      X = makeCY Q;
      T = triangulation X
      L = toricIntersectionNumbers(T, {toList(numColumns matrix T : 1)})
      L === toricIntersectionNumbers X
  Caveat
    The fan must be simplicial and complete (each $(d-1)$-dimensional cone lies in exactly two
    maximal cones); this is checked.  That the fan is a fan (the cones meet in faces) is not checked.
  SeeAlso
    (toricIntersectionNumbers, CalabiYauInToric)
    intersectionNumbers
    toricC2
    "Triangulations::Triangulation"
///

doc ///
  Key
    toricC2
    (toricC2, Triangulation)
    (toricC2, NormalToricVariety)
  Headline
    second Chern class of the anticanonical hypersurface, on all the toric divisors
  Usage
    L = toricC2 T
  Inputs
    T:
      a @TO "Triangulations::Triangulation"@ that is a complete simplicial fan in dimension 4, or a
      complete simplicial 4-dimensional @TO "NormalToricVarieties::NormalToricVariety"@, as for
      @TO (toricIntersectionNumbers, Triangulation, List)@
  Outputs
    L:List
      of the $n$ numbers $c_2(X) \cdot D_a$, $a = 0, \ldots, n-1$, where $X$ is a generic
      anticanonical hypersurface and $D_0, \ldots, D_{n-1}$ are the toric divisors
  Description
    Text
      On $X$, $c(T_X) = \prod_i (1 + D_i) / (1 + \sum_i D_i)$, so $c_2(X) = \sum_{i<j} D_i D_j$ and
      $$c_2(X) \cdot D_a = \sum_{i<j} \int_V D_a D_i D_j (-K),$$
      computed from the triple intersection numbers
      {\tt toricIntersectionNumbers(T, \{\{1, ..., 1\}\})}.  For the quintic threefold, $c_2 \cdot H = 50$.
    Example
      toricC2 toricProjectiveSpace 4
    Text
      For a Calabi-Yau hypersurface given by a fine regular star triangulation, the values on the
      basis divisors are @TO (c2, CalabiYauInToric)@ (for a favorable polytope).
    Example
      Q = reflexivePolytope {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},{-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}};
      X = makeCY Q;
      toricC2 triangulation X
      oo_(basisIndices Q) == c2 X
    Text
      Unlike @TO (c2, CalabiYauInToric)@, this works for any complete simplicial fan, e.g. one from a
      fine regular triangulation of the vectors {\tt rays Q} which is not star (a vex triangulation).
      Different fans give different values, as the Calabi-Yau threefolds differ by flops.
    Example
      Q = reflexivePolytope {{-1,0,0,-1},{-1,0,1,-1},{-1,1,0,-1},{-1,1,1,2},{1,-1,-1,-1},{1,-1,0,0},{1,0,-1,0}};
      Fs = findAllFRVTs Q;
      #Fs
      for F in Fs list toricC2 F
  Caveat
    This is $c_2$ of $X$ only if the generic anticanonical hypersurface $X$ is smooth: true for fine
    regular star triangulations of the rays of a reflexive 4-polytope (Batyrev), and stated by
    MacFadden and Sheridan (arXiv:2512.14817) for all fine regular triangulations of these rays.
    The values are on all the toric divisors; for a non-favorable polytope, the toric divisors do
    not span the Picard group of $X$.
  SeeAlso
    (c2, CalabiYauInToric)
    (toricIntersectionNumbers, Triangulation, List)
    findAllFRVTs
///

doc ///
  Key
    c2
    (c2, CalabiYauInToric)
    [c2, Strategy]
  Headline
    second Chern class values on the Picard basis
  Usage
    L = c2 X
  Inputs
    X:CalabiYauInToric
    Strategy => String
      either {\tt "Toric"} (the default) or {\tt "Schubert2"}, see below
  Outputs
    L:List
      of integers, the values $c_2(X) \cdot D_i$ for each basis divisor $D_i$
  Description
    Text
      Returns the list of integers $\{c_2(X) \cdot D_0, c_2(X) \cdot D_1, \ldots\}$
      where $D_i$ are the divisors in the Picard basis given by @TO basisIndices@.

      Together with the triple intersection numbers, this determines the
      topological type of the Calabi-Yau (up to diffeomorphism equivalences).
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      X = makeCY(Q, PicardRing => R, ID => 0)
      c2 X
      c2Form X
    Text
      With {\tt Strategy => "Schubert2"}, the numbers are computed instead as the integrals
      of $c_2(T_X) D_i$ in the intersection ring of the abstract variety of $X$ (from
      {\tt Schubert2}).  This is slower (much slower when $h^{1,1}$ is large), and the result
      is not cached, but it does not share code with the default method, so it is useful as a
      check.
    Example
      c2(X, Strategy => "Schubert2")
  Caveat
    {\tt Strategy => "Schubert2"} is only implemented for favorable polytopes.
  SeeAlso
    c2Form
    toricC2
    intersectionNumbers
    cubicForm
///

doc ///
  Key
    c2Form
    (c2Form, CalabiYauInToric)
  Headline
    second Chern class as a linear form in the Picard ring
  Usage
    f = c2Form X
  Inputs
    X:CalabiYauInToric
  Outputs
    f:RingElement
      a linear polynomial in the @TO picardRing@ of $X$
  Description
    Text
      Returns $c_2(X)$ expressed as a linear form $\sum c_i \, a_i$ in the
      @TO picardRing@ of $X$, where $c_i = c_2(X) \cdot D_i$.

      This is essentially the same data as @TO (c2, CalabiYauInToric)@,
      but expressed as a ring element.
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      X = makeCY(Q, PicardRing => R, ID => 0)
      c2Form X
      ring c2Form X === R
  SeeAlso
    c2
    cubicForm
    picardRing
///

doc ///
  Key
    cubicForm
    (cubicForm, CalabiYauInToric)
  Headline
    cubic intersection form as a polynomial in the Picard ring
  Usage
    f = cubicForm X
  Inputs
    X:CalabiYauInToric
  Outputs
    f:RingElement
      a cubic polynomial in the @TO picardRing@ of $X$
  Description
    Text
      Returns the cubic intersection form $\sum d_{ijk} \, a_i \, a_j \, a_k$
      in the @TO picardRing@ of $X$.  The coefficient of the monomial
      $a_i \, a_j \, a_k$ (with $i \le j \le k$) is the multinomial coefficient
      times the triple intersection number $D_i \cdot D_j \cdot D_k$.

      This encodes the same data as @TO (intersectionNumbers, CalabiYauInToric)@
      but as a polynomial.
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      Xs = findAllCYs(Q, PicardRing => R)
      Xs/cubicForm
      Xs/(X -> c2Form X)
  SeeAlso
    intersectionNumbers
    c2Form
    picardRing
///

doc ///
  Key
    toricMoriCone
    (toricMoriCone, CalabiYauInToric)
    (toricMoriCone, NormalToricVariety, List)
  Headline
    the Mori cone of the ambient toric variety restricted to the Picard basis
  Usage
    C = toricMoriCone X
    C = toricMoriCone(V, basisIndices)
  Inputs
    X:CalabiYauInToric
    V:NormalToricVariety
    basisIndices:List
  Outputs
    C:Cone
  Description
    Text
      Computes the Mori cone (cone of effective curves) of the ambient toric
      variety, restricted to the Picard basis of the Calabi-Yau.  This is a
      polyhedral cone in $\RR^{h^{1,1}}$.

      Currently only works for favorable polytopes.
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      X = makeCY(Q, PicardRing => R, ID => 0)
      C = toricMoriCone X
      rays C
  SeeAlso
    toricMoriConeCap
///

doc ///
  Key
    toricMoriConeCap
    (toricMoriConeCap, CalabiYauInToric)
  Headline
    intersection of Mori cones over all triangulations
  Usage
    L = toricMoriConeCap X
  Inputs
    X:CalabiYauInToric
  Outputs
    L:List
      of lists of integers, the rays of the intersection cone
  Description
    Text
      For a given reflexive polytope, different triangulations give different
      toric Mori cones.  This function computes the intersection (``cap'') of
      the Mori cones over all triangulations that are equivalent to $X$
      (i.e., have the same 2-face restriction).  The actual Mori cone of $X$ is
      contained in this one.

      The result is returned as a list of ray vectors (lists of integers).
      Returns  @TT "null"@ if $X$ is not favorable.
    Example
      Q = reflexivePolytope(
          {{-1,-1,-1,-1},{-1,-1,-1,0},{-1,-1,0,2},
           {-1,0,-1,-1},{0,-1,-1,-1},{1,-1,0,-1},{1,2,2,2}},
          ID => 7)
      R = ZZ[a,b,c];
      X = makeCY(Q, PicardRing => R, ID => 0)
      toricMoriConeCap X
  SeeAlso
    toricMoriCone
///
