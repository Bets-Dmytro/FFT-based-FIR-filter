library IEEE;
use IEEE.std_logic_1164.all; 
Use	IEEE.std_logic_arith.all; 

entity FFT_FILTER2 is          
	generic	(
		iwidth: INTEGER:=8;		
		owidth: INTEGER:=8;   
		wwidth: INTEGER:=8;  			
		n:INTEGER:=7 ;			
		reall:INTEGER:= 1  
		);  
	port (
		CLK: in STD_LOGIC;
		RST: in STD_LOGIC;
		CE: in STD_LOGIC;	  
		START: in STD_LOGIC; 
		DATAE: in STD_LOGIC; 
		FILTER: in STD_LOGIC_VECTOR (1 downto 0);		
		L1:in STD_LOGIC_VECTOR (n-1 downto 0); 
		H1:in STD_LOGIC_VECTOR (n-1 downto 0); 
		L2:in STD_LOGIC_VECTOR (n-1 downto 0); 
		H2:in STD_LOGIC_VECTOR (n-1 downto 0); 
		
		DATAIRE: in STD_LOGIC_VECTOR (iwidth-1 downto 0);
		DATAIIM: in STD_LOGIC_VECTOR (iwidth-1 downto 0);
		READY: out STD_LOGIC;		  
		DATAORE: out STD_LOGIC_VECTOR (owidth-1 downto 0);
		DATAOIM: out STD_LOGIC_VECTOR (owidth-1 downto 0);
		
		SPRDY: out STD_LOGIC;	
		WESP: out STD_LOGIC;	   
		SPRE: out STD_LOGIC_VECTOR (owidth-1 downto 0);
		SPIM: out STD_LOGIC_VECTOR (owidth-1 downto 0);
		FREQ:out STD_LOGIC_VECTOR (n-1 downto 0); 
		SPEXP:out STD_LOGIC_VECTOR (3 downto 0)	  
		);
end FFT_FILTER2;

architecture ALFFT_CoreS of FFT_Filter2 is      
	
	component  ALFFT_Core is          
		generic	(	ifft: INTEGER:=0;	    
			iwidth: INTEGER:=8 	;		
			owidth: INTEGER:=8 	;   	
			wwidth: INTEGER:=8;  			
			n:INTEGER:=7 ;
			reall:INTEGER:= 0 
			);  
		port (
			CLK: in STD_LOGIC;
			RST: in STD_LOGIC;
			CE: in STD_LOGIC;
			START: in STD_LOGIC;
			DATAE: in STD_LOGIC;
			DATAIRE: in STD_LOGIC_VECTOR (iwidth-1 downto 0);
			DATAIIM: in STD_LOGIC_VECTOR (iwidth-1 downto 0);
			FFTRDY: out STD_LOGIC;
			READY: out STD_LOGIC;
			WERES: out STD_LOGIC;    
			ADDRRES: out STD_LOGIC_VECTOR (n-1 downto 0);    
			DATAORE: out STD_LOGIC_VECTOR (owidth-1 downto 0);
			DATAOIM: out STD_LOGIC_VECTOR (owidth-1 downto 0);
			EXP: out STD_LOGIC_VECTOR (3 downto 0)	
			);
	end component;        
	
	component ALFFT_Corei is          
		generic	(width: INTEGER:=8 	;   	
			wwidth: INTEGER:=8;  			
			n:INTEGER:=7 ;
			reall:INTEGER:= 0 
			);  
		port (
			CLK: in STD_LOGIC;
			RST: in STD_LOGIC;
			CE: in STD_LOGIC; 
			START: in STD_LOGIC;
			FILTER: in STD_LOGIC_VECTOR (1 downto 0);		
			L1:in STD_LOGIC_VECTOR (n-1 downto 0);		 
			H1:in STD_LOGIC_VECTOR (n-1 downto 0);		 
			L2:in STD_LOGIC_VECTOR (n-1 downto 0);
			H2:in STD_LOGIC_VECTOR (n-1 downto 0);
			DATAE: in STD_LOGIC;
			DATAIRE: in STD_LOGIC_VECTOR (width-1 downto 0);
			DATAIIM: in STD_LOGIC_VECTOR (width-1 downto 0);
			FFTRDY: out STD_LOGIC;
			READY: out STD_LOGIC;
			WERES: out STD_LOGIC;    
			ADDRRES: inout STD_LOGIC_VECTOR (n-1 downto 0);    
			DATAORE: out STD_LOGIC_VECTOR (width-1 downto 0);
			DATAOIM: out STD_LOGIC_VECTOR (width-1 downto 0);
			EXP: out STD_LOGIC_VECTOR (3 downto 0)	
			);
	end component ;
	component DENORM is	
		generic	(width: integer :=8	;	
			n:INTEGER:=7 ;
			reall:INTEGER:= 0 
            );
		port (
			CLK: in STD_LOGIC;
			RST: in STD_LOGIC;
			CE: in STD_LOGIC;	 
			DATAE: in STD_LOGIC;
			START: in STD_LOGIC;      
			INIT: in STD_LOGIC;      
			WERES: in STD_LOGIC;    
			SPRDY: in STD_LOGIC; 
			ADDRRES: in STD_LOGIC_VECTOR (n-1 downto 0);    
			EXPI: in STD_LOGIC_VECTOR (3 downto 0);	
			EXPF: in STD_LOGIC_VECTOR (3 downto 0);	
			REDI: in STD_LOGIC_VECTOR (width-1 downto 0);
			IMDI: in STD_LOGIC_VECTOR (width-1 downto 0);	  
			RDY: out STD_LOGIC;	
			REDO: out STD_LOGIC_VECTOR (width-1 downto 0);
			IMDO: out STD_LOGIC_VECTOR (width-1 downto 0)
			);
	end	component;
	
	signal		REDI:  STD_LOGIC_VECTOR (owidth-1 downto 0);
	signal		IMDI:  STD_LOGIC_VECTOR (owidth-1 downto 0);	  
	signal		REDO: STD_LOGIC_VECTOR (owidth-1 downto 0);
	signal		IMDO:  STD_LOGIC_VECTOR (owidth-1 downto 0);
	signal  	INITOVERF:     STD_LOGIC;    
	signal		WEspi:  STD_LOGIC;
	signal		sprdyi: STD_LOGIC;
	signal		WEres: STD_LOGIC;            
	signal		fftrdy,ifftrdy:  STD_LOGIC;									  
	signal		EVEN:  STD_LOGIC;			 
	signal		ADDRW: STD_LOGIC_VECTOR (n - 1 downto 0);  
	signal	    MODE: STD_LOGIC_VECTOR (1 downto 0); 
	signal	   SPREi,SPIMi,DRE,DIM:STD_LOGIC_VECTOR (owidth-1 downto 0);
	signal    EXPF,EXPI:STD_LOGIC_VECTOR (3 downto 0);
	signal	   addrres,address: STD_LOGIC_VECTOR (n-1 downto 0); 
	signal DIRE,DIIM:    STD_LOGIC_VECTOR (iwidth-1 downto 0);
	constant vcc:STD_LOGIC:='1';  
	signal sno1,sno2,sno3:integer;
	
begin                     
	
	DIRE<=DATAIRE;
	DIIM<=DATAIIM;
	
	FFT_F:	 ALFFT_Core   
	generic map	(ifft=>0,	   
		iwidth=>iwidth,		
		owidth=>owidth,   	
		wwidth=>wwidth,  			
		n=>n,
		reall=>reall 
		)  
	port map (CLK,RST,CE,
		START=>START,
		DATAE=>DATAE,
		DATAIRE=>DIRE,
		DATAIIM=>DIIM,
		FFTRDY=>fftrdy,
		READY=>sprdyi,
		WERES=>wespi,    
		ADDRRES=>address,   
		DATAORE=>SPREi,
		DATAOIM=>SPIMi,
		EXP=>expf
		);	
		
		
		WESP<=wespi;	 
		SPRDY<=sprdyi;
		SPRE<=SPREi;
		SPIM<=SPIMi;
		SPEXP<=expf;
		FREQ<=address;
	
	FFT_I:	 ALFFT_Corei 
	generic map	(width=>owidth,   	
		wwidth=>wwidth,  			
		n=>n,
		reall=>reall  
		)  
	port map(CLK,RST,CE, 
		START=>sprdyi,
		FILTER=>FILTER,		
		L1=>L1,		 
		H1=>H1,		 
		L2=>L2,
		H2=>H2,
		DATAE=>wespi,
		DATAIRE=>SPREi,
		DATAIIM=>SPIMi,
		FFTRDY=>open,
		READY=>ifftrdy,
		WERES=>weres,    
		ADDRRES=>addrres,   
		DATAORE=>DRE,
		DATAOIM=>DIM,
		EXP=>EXPi	
		);
	

	U_OUT: DENORM	
	generic	 map(width=>owidth,	
		n=>n,	 
		reall=>reall)
	port map(CLK,RST,CE,	 
		DATAE=>DATAE,
		START=>start,
		INIT=> ifftrdy,
		WERES=>weres,    
		ADDRRES=>addrres,
		SPRDY=>SPRDYi,
		EXPI=>expi,	
		EXPF=>expf,	
		REDI=>DRE,
		IMDI=>DIM,	  
		RDY=>READY,	
		REDO=>REDO,
		IMDO=>IMDO
		);
	
	DATAORE<=REDO ;
	DATAOIM<=IMDO ;
	
	
end ALFFT_CoreS;
