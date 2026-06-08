// File: lib_postgresql.agc
// Created: 25-03-08

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

type TConnectionData

	IP as string
	Port as integer
	User as string
	Database as string
	Password as string
	Timeout as integer
	WaitLoop as integer
	Socket as integer
	MsgLog as string[-1]
	Connected as integer
	Idle as integer

endtype

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

type TUTF8Char
		
	Char as string
	Bytes as integer[3]
	UnicodeValue as integer
	
endtype

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

type TInt32
		
	Bytes as integer[3]
	IntValue as integer
	
endtype

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function TransformUTF8BytesToInteger(UTF8Char ref as TUTF8Char)
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function TransformUTF8IntegerToBytes(UTF8Char ref as TUTF8Char)
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function TransformInt32BytesToInteger(Int32 ref as TInt32)
	
	Int32.IntValue = Int32.Bytes[3] + 255 * Int32.Bytes[2] + 255 ^ 2 * Int32.Bytes[1] + 255 ^ 3 * Int32.Bytes[0]
	
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function TransformInt32IntegerToBytes(Int32 ref as TInt32)
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function GetUTF8Char(Byte)

	local Char as string
	
	// need array of byte
	Char = chr(Byte)

endfunction char

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_FlushSocket(Data ref as TConnectionData)
	
	local Flush as integer
	
	Flush = FlushSocket(Data.Socket)
	if Flush = 1 then Data.Idle = 0
	
endfunction Flush

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SetUTF8StringToSocket(Data ref as TConnectionData,Value as string)
	
	local i as integer
	
	for i=1 to len(Value)
		SendSocketbyte(Data.Socket,asc(mid(Value,i,1)))
	next i
	
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SetInt32ToSocket(Data ref as TConnectionData,Value as integer)
	
	// split agk integer into bytes
	
	// ascii version
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,Value)

endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendStartupMessage(Data ref as TConnectionData)
		
	local CalcLen as integer
	local Flush as integer
	
	CalcLen = 4+4+len("User")+len(Data.User)+3
	
	if len(Data.Database) > 0
		CalcLen = CalcLen+len("Database")+len(Data.Database)+2
	endif
	
	// int(32) message length
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,CalcLen)
	
	// int(32) protocol version
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,3)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	
	// string(utf8) name/value pair
	// user required
	PSQL_SetUTF8StringToSocket(Data,"user")
	SendSocketbyte(Data.Socket,0)
	PSQL_SetUTF8StringToSocket(Data,Data.User)
	SendSocketbyte(Data.Socket,0)
	// database optional else default
	if len(Data.Database) > 0		
		PSQL_SetUTF8StringToSocket(Data,"database")
		SendSocketbyte(Data.Socket,0)
		PSQL_SetUTF8StringToSocket(Data,Data.Database)
		SendSocketbyte(Data.Socket,0)
	endif
	
	// end terminator
	SendSocketbyte(Data.Socket,0)
	
	Flush = PSQL_FlushSocket(Data)
	
endfunction Flush

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendSASLInitialResponse(Data ref as TConnectionData)
	
	
	// char byte message type
	SendSocketbyte(Data.Socket,asc("p"))
	
	// int(32) message length
	
	// string(utf8) auth method
	
	// int(32) Length SASL mechanism specific "Initial Client Response" that follows
	// or -1 if there is no Initial Response
		
	// Byte *N SASL mechanism specific "Initial Response".

endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendSASLResponse(Data ref as TConnectionData)

	// char byte message type
	SendSocketbyte(Data.Socket,asc("p"))
	
	// int(32) message length
	
	// Byte *N SASL mechanism specific message data.

endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendPasswordMessage(Data ref as TConnectionData,HashPassword as integer)
	
	local CalcLen as integer
	local Flush as integer
	local Hash as string
	
	if HashPassword = 1
		Hash = sha256(Data.Password)
	else
		Hash = Data.Password
	endif
			
	CalcLen = 4+len(Hash)+1
		
	// char byte message type
	SendSocketbyte(Data.Socket,asc("p"))
	
	// int(32) message length
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,CalcLen)
	
	// string(utf8) password
	PSQL_SetUTF8StringToSocket(Data,Hash)
	
	SendSocketbyte(Data.Socket,0)
	
	Flush = PSQL_FlushSocket(Data)
	
endfunction Flush

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendSQLQuery(Data ref as TConnectionData,SQL as string)

	local CalcLen as integer
	local Flush as integer
	
	CalcLen = 4+len(SQL)+1
	
	// char byte message type
	SendSocketbyte(Data.Socket,asc("Q"))
	
	// int(32) message length
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,CalcLen)
	
	// str(utf8) sql
	PSQL_SetUTF8StringToSocket(Data,SQL)
	
	SendSocketbyte(Data.Socket,0)

	Flush = PSQL_FlushSocket(Data)

endfunction Flush

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SendTerminate(Data ref as TConnectionData)
		
	local Flush as integer
	
	SendSocketbyte(Data.Socket,asc("X"))
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,0)
	SendSocketbyte(Data.Socket,4)
	
	Flush = PSQL_FlushSocket(Data)
		
endfunction Flush

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_ResponseWorker(Data ref as TConnectionData)

	local Bytes as integer[-1]
	local Response as string
	local ResponseType as string
	local BytesAvailable as integer
	local i as integer
	local LOM as TInt32
	local AuthMethod as TInt32
	local LenColumn as TInt32
	local ReadyForQuery as integer
	local MessagePos as integer

	if Data.Connected = 1
		if Data.Idle = 0
			
			ReadyForQuery = 0
		
			// check for response
			if Data.Idle = 0
				if Data.MsgLog[Data.MsgLog.Length] <> "wait for response"
					PSQL_MsgLogAdd(Data.MsgLog,"wait for response")
				endif
			endif
					
			i = 0
			BytesAvailable = 0
			while BytesAvailable = 0 and i < Data.Timeout / Data.WaitLoop
	
				BytesAvailable = GetSocketBytesAvailable(Data.Socket)
				if BytesAvailable > 0
					PSQL_MsgLogAdd(Data.MsgLog,Str(BytesAvailable) + " bytes received")
				else
					Sleep(Data.WaitLoop)
				endif
				
				inc i
				
				PSQL_MsgLogShow(Data.MsgLog)
	
			endwhile
		
			// read response
			if BytesAvailable > 0
				Bytes.Length = -1
				while GetSocketBytesAvailable(Data.Socket) > 0
					Bytes.Insert(GetSocketByte(Data.Socket))				
				endwhile
			endif
			
			// analyze response
			if Bytes.Length >= 0
				
				MessagePos = 0
				while MessagePos < Bytes.Length
				
					// message type
					ResponseType = Chr(Bytes[MessagePos + 0])
					
					// message len
					LOM.Bytes[0] = Bytes[MessagePos + 1]
					LOM.Bytes[1] = Bytes[MessagePos + 2]
					LOM.Bytes[2] = Bytes[MessagePos + 3]
					LOM.Bytes[3] = Bytes[MessagePos + 4]
					
					TransformInt32BytesToInteger(LOM)
					
					if ResponseType <> "S"
						PSQL_MsgLogAdd(Data.MsgLog,"Response Type: " + ResponseType + " Message Len: " + Str(Lom.IntValue))
					endif
					
					// message			
					select ResponseType
						
						case "R"
							
							AuthMethod.Bytes[0] = Bytes[MessagePos + 5]
							AuthMethod.Bytes[1] = Bytes[MessagePos + 6]
							AuthMethod.Bytes[2] = Bytes[MessagePos + 7]
							AuthMethod.Bytes[3] = Bytes[MessagePos + 8]
							
							TransformInt32BytesToInteger(AuthMethod)
							
							select AuthMethod.IntValue
								case 0
									PSQL_MsgLogAdd(Data.MsgLog,"Auth OK")
								endcase
								
								case 3
									PSQL_MsgLogAdd(Data.MsgLog,"Auth clear Password")
									PSQL_SendPasswordMessage(Data,0)
								endcase
								
								case 5
									PSQL_MsgLogAdd(Data.MsgLog,"Auth MD5")
								endcase
								
								case 10
									PSQL_MsgLogAdd(Data.MsgLog,"Auth SASL")
								endcase
							endselect
							
						endcase
						
						case "S"
						endcase
						
						case "K"
							Response = Str(Bytes[MessagePos+8+8])
							if Bytes[MessagePos+8+8] = 0 then Response = Response + " All fine"
							if Bytes[MessagePos+8+8] = 1 then Response = Response + " Send keepalive Message"
							PSQL_MsgLogAdd(Data.MsgLog,Response)
						endcase
						
						case "Z"
							if Chr(Bytes[MessagePos + 5]) = "I"
								PSQL_MsgLogAdd(Data.MsgLog,"Ready for Query")
								ReadyForQuery = 1
								Data.Idle = 1
							endif
						endcase
						
						case "D"						
							LenColumn.Bytes[0] = Bytes[MessagePos+1+4+2+0]
							LenColumn.Bytes[1] = Bytes[MessagePos+1+4+2+1]
							LenColumn.Bytes[2] = Bytes[MessagePos+1+4+2+2]
							LenColumn.Bytes[3] = Bytes[MessagePos+1+4+2+3]
						
							TransformInt32BytesToInteger(LenColumn)
						
							for i = MessagePos+4+2+4 to MessagePos+4+2+4+LenColumn.IntValue
								Response = Response + getUTF8Char(Bytes[i])
							next i
							PSQL_MsgLogAdd(Data.MsgLog,Response)
						endcase
						
						case default
							Response = ""
							if LOM.IntValue > 4
								for i = MessagePos + 5 to LOM.IntValue
									Response = Response + getUTF8Char(Bytes[i])
									if Len(Response) > 40
										PSQL_MsgLogAdd(Data.MsgLog,Response)
										Response = ""
									endif
								next i
								PSQL_MsgLogAdd(Data.MsgLog,Response)
							endif
						endcase
						
					endselect
				
					MessagePos = MessagePos + LOM.IntValue + 1
				
				endwhile
				
			endif
			
		endif	
	endif
									
endfunction ReadyForQuery

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_MsgLogAdd(MsgLog ref as string[],Msg as string)
	
	MsgLog.Insert(Msg)
	PSQL_MsgLogShow(MsgLog)
	
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_MsgLogShow(MsgLog ref as string[])

	local i as integer	
	
	Print(ScreenFPS())
	Print("---------------------------------------------------")
	Print("MessageLog:")
	Print("---------------------------------------------------")
	for i = 0 to 30
		if MsgLog.Length - i >= 0 then Print(MsgLog[MsgLog.Length-i])
	next i
	Sync()
	
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_ConnectionDataSet(Data ref as TConnectionData,IP as string,Port as integer,User as string,Database as string,Password as string,Timeout as integer,WaitLoop as integer)

	Data.IP = IP
	if Len(IP) = 0 then Data.IP = "127.0.0.1"
	
	Data.Port = Port
	if Port = 0 then Data.Port = 5432
	
	Data.User = User
	if Len(User) = 0 then Data.User = "postgres"

	Data.Database = Database
	if Len(Database) then Data.Database = "postgres"
	
	Data.Password = Password
	if Len(Password) = 0 then Password = ""
	
	Data.Socket = 0
	Data.Connected = 0
	
	Data.Timeout = Timeout
	if Timeout = 0 then Data.Timeout = 150
	
	Data.WaitLoop = WaitLoop
	if WaitLoop = 0 then Data.WaitLoop = 10
	
endfunction

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SocketOpen(Data ref as TConnectionData)

	local i as integer
	
	PSQL_MsgLogAdd(Data.MsgLog,"connect to socket")
	Data.Socket = connectSocket(Data.IP,Data.Port,Data.Timeout)

	i = 0
	Data.Connected = 0
	while Data.Connected = 0 and i < Data.Timeout / Data.WaitLoop
	
		if getSocketconnected(Data.Socket)
			Data.Connected = 1
			PSQL_MsgLogAdd(Data.MsgLog,"socket connected")
		else			
			Sleep(Data.WaitLoop)
		endif
		
		inc i
		
	endwhile
	
	if Data.Connected = 0
		PSQL_MsgLogAdd(Data.MsgLog,"socket timeout")
	endif
	
endfunction Data.Connected

// ---------------------------------------------------------------------------------
//
// ---------------------------------------------------------------------------------

function PSQL_SocketClose(Data ref as TConnectionData)
	
	if PSQL_SendTerminate(Data) = 1
		DeleteSocket(Data.Socket)
		Data.Connected = 0
	endif
	
endfunction




