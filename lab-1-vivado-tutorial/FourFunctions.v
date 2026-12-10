// Define the module and inputs and outputs pins
module FourFunctions(input A, input B, input C, output O1, output O2, output O3, output O4);

	// The anot is driven by inverts A input 
	assign anot = ~A;

	// The bnot is driven by invert B input 
	assign bnot = ~B;

	// The cnot is driven by invert C input 
	assign cnot = ~C;
	
	// The ac is driven by logical AND logical function of A and C input 
	assign ac = A && C;
	
	// The anot_b is driven by logical AND logical function of anot and C input 
	assign anot_b = anot &&  B;
	
	// The bc is driven by logical AND logical function of B and C input 
	assign bc = B && C;
	
	// The aorcnot is driven by logical OR logical function of A input and cnot 
	assign aorcnot = A || cnot;
	
	// The abnot is driven by logical AND logical function of A input and bnot 
	assign abnot = A && bnot;
	
	// The ab_not is driven by invert logical AND logical function of A and B input 
	assign ab_not = ~(A && B);
	
	// The cnotbnot_not is driven by invert logical AND logical function of cnot and bnot 
	assign cnotbnot_not = ~(cnot && bnot);

	// Assign the outputs with the internal variables
	assign O1 = ac || anot_b;
	assign O2 = aorcnot && bc;
	assign O3 = abnot || C;
	assign O4 = ~(ab_not && cnotbnot_not);

endmodule

