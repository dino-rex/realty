-- dbo.CheckLocationHaveContractId [SQL_STORED_PROCEDURE]







CREATE PROCEDURE [dbo].[CheckLocationHaveContractId]
	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

  BEGIN 
	-- returns 0 if no active contract id is present
	-- returns the contract id if active contract id is present
	IF EXISTS ( 	SELECT 	1
	FROM	Contract
	WHERE	LocationId = @LocationId
	AND Active = 1)	
		SELECT ContractId
		FROM    Contract 
		WHERE LocationId = @LocationId AND Active = 1
	ELSE
		SELECT 0 AS ContractId
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN


GO

-- dbo.CheckTenantIdentity [SQL_STORED_PROCEDURE]







CREATE                PROCEDURE [dbo].[CheckTenantIdentity]
	@FirstName		varchar(50),
	@LastName		varchar(50),
	@DateOfBirth		varchar(10),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int
SET DATEFORMAT dmy

  BEGIN 
	SELECT * FROM [Tenant]
	WHERE FirstName = @FirstName 
	AND LastName = @LastName
	AND DateOfBirth = @DateOfBirth
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN


GO

-- dbo.DeleteAddressBuffer [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.DeleteAddressBuffer    Script Date: 5/09/2008 5:22:11 PM ******/

CREATE    PROCEDURE dbo.DeleteAddressBuffer
	@Output	varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
  BEGIN 
		DELETE FROM [AddressBuffer]
  END



SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN


GO

-- dbo.DeleteRentReceiptBuffer [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.GetLocationStatusList    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE     PROCEDURE dbo.DeleteRentReceiptBuffer
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

DELETE FROM RentReceiptBuffer

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.DeleteUser [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.DeleteUser    Script Date: 5/09/2008 5:22:11 PM ******/

CREATE  PROCEDURE dbo.DeleteUser

	@UserId		int,
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

IF (EXISTS ( 	SELECT 	1
		FROM		[User]
		WHERE	UserId = @UserId ) 
	AND (@UserId <> 1) 
	AND (@UserId <> 2) )

	BEGIN 
		DELETE FROM	[User]
		WHERE		UserId = @UserId
	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN
GO

-- dbo.dt_addtosourcecontrol [SQL_STORED_PROCEDURE]
create proc dbo.dt_addtosourcecontrol
    @vchSourceSafeINI varchar(255) = '',
    @vchProjectName   varchar(255) ='',
    @vchComment       varchar(255) ='',
    @vchLoginName     varchar(255) ='',
    @vchPassword      varchar(255) =''

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId = 0

declare @iStreamObjectId int
select @iStreamObjectId = 0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

declare @vchDatabaseName varchar(255)
select @vchDatabaseName = db_name()

declare @iReturnValue int
select @iReturnValue = 0

declare @iPropertyObjectId int
declare @vchParentId varchar(255)

declare @iObjectCount int
select @iObjectCount = 0

    exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
    if @iReturn <> 0 GOTO E_OAError


    /* Create Project in SS */
    exec @iReturn = sp_OAMethod @iObjectId,
                                'AddProjectToSourceSafe',
                                NULL,
                                @vchSourceSafeINI,
                                @vchProjectName output,
                                @@SERVERNAME,
                                @vchDatabaseName,
                                @vchLoginName,
                                @vchPassword,
                                @vchComment


    if @iReturn <> 0 GOTO E_OAError

    exec @iReturn = sp_OAGetProperty @iObjectId, 'GetStreamObject', @iStreamObjectId OUT

    if @iReturn <> 0 GOTO E_OAError

    /* Set Database Properties */

    begin tran SetProperties

    /* add high level object */

    exec @iPropertyObjectId = dbo.dt_adduserobject_vcs 'VCSProjectID'

    select @vchParentId = CONVERT(varchar(255),@iPropertyObjectId)

    exec dbo.dt_setpropertybyid @iPropertyObjectId, 'VCSProjectID', @vchParentId , NULL
    exec dbo.dt_setpropertybyid @iPropertyObjectId, 'VCSProject' , @vchProjectName , NULL
    exec dbo.dt_setpropertybyid @iPropertyObjectId, 'VCSSourceSafeINI' , @vchSourceSafeINI , NULL
    exec dbo.dt_setpropertybyid @iPropertyObjectId, 'VCSSQLServer', @@SERVERNAME, NULL
    exec dbo.dt_setpropertybyid @iPropertyObjectId, 'VCSSQLDatabase', @vchDatabaseName, NULL

    if @@error <> 0 GOTO E_General_Error

    commit tran SetProperties

    declare cursorProcNames cursor for
        select convert(varchar(255), name) from sysobjects where type = 'P' and name not like 'dt_%'
    open cursorProcNames

    while 1 = 1
    begin
        declare @vchProcName varchar(255)
        fetch next from cursorProcNames into @vchProcName
        if @@fetch_status <> 0
            break

        select colid, text into #ProcLines
        from syscomments
        where id = object_id(@vchProcName)
        order by colid

        declare @iCurProcLine int
        declare @iProcLines int
        select @iCurProcLine = 1
        select @iProcLines = (select count(*) from #ProcLines)
        while @iCurProcLine <= @iProcLines
        begin
            declare @pos int
            select @pos = 1
            declare @iCurLineSize int
            select @iCurLineSize = len((select text from #ProcLines where colid = @iCurProcLine))
            while @pos <= @iCurLineSize
            begin
                declare @vchProcLinePiece varchar(255)
                select @vchProcLinePiece = convert(varchar(255),
                    substring((select text from #ProcLines where colid = @iCurProcLine),
                              @pos, 255 ))
                exec @iReturn = sp_OAMethod @iStreamObjectId, 'AddStream', @iReturnValue OUT, @vchProcLinePiece
                if @iReturn <> 0 GOTO E_OAError
                select @pos = @pos + 255
            end
            select @iCurProcLine = @iCurProcLine + 1
        end
        drop table #ProcLines

        exec @iReturn = sp_OAMethod @iObjectId,
                                    'CheckIn_StoredProcedure',
                                    NULL,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sServerName = @@SERVERNAME,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sObjectName = @vchProcName,
                                    @sComment = @vchComment,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword,
                                    @iVCSFlags = 0,
                                    @iActionFlag = 0,
                                    @sStream = ''

        if @iReturn = 0 select @iObjectCount = @iObjectCount + 1

    end

CleanUp:
	close cursorProcNames
	deallocate cursorProcNames
    select @vchProjectName
    select @iObjectCount
    return

E_General_Error:
    /* this is an all or nothing.  No specific error messages */
    goto CleanUp

E_OAError:
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_addtosourcecontrol_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_addtosourcecontrol_u
    @vchSourceSafeINI nvarchar(255) = '',
    @vchProjectName   nvarchar(255) ='',
    @vchComment       nvarchar(255) ='',
    @vchLoginName     nvarchar(255) ='',
    @vchPassword      nvarchar(255) =''

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId = 0

declare @iStreamObjectId int
select @iStreamObjectId = 0

declare @VSSGUID nvarchar(100)
select @VSSGUID = N'SQLVersionControl.VCS_SQL'

declare @vchDatabaseName varchar(255)
select @vchDatabaseName = db_name()

declare @iReturnValue int
select @iReturnValue = 0

declare @iPropertyObjectId int
declare @vchParentId nvarchar(255)

declare @iObjectCount int
select @iObjectCount = 0

    exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
    if @iReturn <> 0 GOTO E_OAError


    /* Create Project in SS */
    exec @iReturn = sp_OAMethod @iObjectId,
                                'AddProjectToSourceSafe',
                                NULL,
                                @vchSourceSafeINI,
                                @vchProjectName output,
                                @@SERVERNAME,
                                @vchDatabaseName,
                                @vchLoginName,
                                @vchPassword,
                                @vchComment


    if @iReturn <> 0 GOTO E_OAError

    exec @iReturn = sp_OAGetProperty @iObjectId, N'GetStreamObject', @iStreamObjectId OUT

    if @iReturn <> 0 GOTO E_OAError

    /* Set Database Properties */

    begin tran SetProperties

    /* add high level object */

    exec @iPropertyObjectId = dbo.dt_adduserobject_vcs 'VCSProjectID'

    select @vchParentId = CONVERT(nvarchar(255),@iPropertyObjectId)

    exec dbo.dt_setpropertybyid_u @iPropertyObjectId, 'VCSProjectID', @vchParentId , NULL
    exec dbo.dt_setpropertybyid_u @iPropertyObjectId, 'VCSProject' , @vchProjectName , NULL
    exec dbo.dt_setpropertybyid_u @iPropertyObjectId, 'VCSSourceSafeINI' , @vchSourceSafeINI , NULL
    exec dbo.dt_setpropertybyid_u @iPropertyObjectId, 'VCSSQLServer', @@SERVERNAME, NULL
    exec dbo.dt_setpropertybyid_u @iPropertyObjectId, 'VCSSQLDatabase', @vchDatabaseName, NULL

    if @@error <> 0 GOTO E_General_Error

    commit tran SetProperties

    declare cursorProcNames cursor for
        select convert(nvarchar(255), name) from sysobjects where type = N'P' and name not like N'dt_%'
    open cursorProcNames

    while 1 = 1
    begin
        declare @vchProcName nvarchar(255)
        fetch next from cursorProcNames into @vchProcName
        if @@fetch_status <> 0
            break

        select colid, text into #ProcLines
        from syscomments
        where id = object_id(@vchProcName)
        order by colid

        declare @iCurProcLine int
        declare @iProcLines int
        select @iCurProcLine = 1
        select @iProcLines = (select count(*) from #ProcLines)
        while @iCurProcLine <= @iProcLines
        begin
            declare @pos int
            select @pos = 1
            declare @iCurLineSize int
            select @iCurLineSize = len((select text from #ProcLines where colid = @iCurProcLine))
            while @pos <= @iCurLineSize
            begin
                declare @vchProcLinePiece nvarchar(255)
                select @vchProcLinePiece = convert(nvarchar(255),
                    substring((select text from #ProcLines where colid = @iCurProcLine),
                              @pos, 255 ))
                exec @iReturn = sp_OAMethod @iStreamObjectId, N'AddStream', @iReturnValue OUT, @vchProcLinePiece
                if @iReturn <> 0 GOTO E_OAError
                select @pos = @pos + 255
            end
            select @iCurProcLine = @iCurProcLine + 1
        end
        drop table #ProcLines

        exec @iReturn = sp_OAMethod @iObjectId,
                                    'CheckIn_StoredProcedure',
                                    NULL,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sServerName = @@SERVERNAME,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sObjectName = @vchProcName,
                                    @sComment = @vchComment,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword,
                                    @iVCSFlags = 0,
                                    @iActionFlag = 0,
                                    @sStream = ''

        if @iReturn = 0 select @iObjectCount = @iObjectCount + 1

    end

CleanUp:
	close cursorProcNames
	deallocate cursorProcNames
    select @vchProjectName
    select @iObjectCount
    return

E_General_Error:
    /* this is an all or nothing.  No specific error messages */
    goto CleanUp

E_OAError:
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_adduserobject [SQL_STORED_PROCEDURE]
/*
**	Add an object to the dtproperties table
*/
create procedure dbo.dt_adduserobject
as
	set nocount on
	/*
	** Create the user object if it does not exist already
	*/
	begin transaction
		insert dbo.dtproperties (property) VALUES ('DtgSchemaOBJECT')
		update dbo.dtproperties set objectid=@@identity 
			where id=@@identity and property='DtgSchemaOBJECT'
	commit
	return @@identity

GO

-- dbo.dt_adduserobject_vcs [SQL_STORED_PROCEDURE]
create procedure dbo.dt_adduserobject_vcs
    @vchProperty varchar(64)

as

set nocount on

declare @iReturn int
    /*
    ** Create the user object if it does not exist already
    */
    begin transaction
        select @iReturn = objectid from dbo.dtproperties where property = @vchProperty
        if @iReturn IS NULL
        begin
            insert dbo.dtproperties (property) VALUES (@vchProperty)
            update dbo.dtproperties set objectid=@@identity
                    where id=@@identity and property=@vchProperty
            select @iReturn = @@identity
        end
    commit
    return @iReturn



GO

-- dbo.dt_checkinobject [SQL_STORED_PROCEDURE]
create proc dbo.dt_checkinobject
    @chObjectType  char(4),
    @vchObjectName varchar(255),
    @vchComment    varchar(255)='',
    @vchLoginName  varchar(255),
    @vchPassword   varchar(255)='',
    @iVCSFlags     int = 0,
    @iActionFlag   int = 0,   /* 0 => AddFile, 1 => CheckIn */
    @txStream1     Text = '', /* There is a bug that if items are NULL they do not pass to OLE servers */
    @txStream2     Text = '',
    @txStream3     Text = ''


as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId = 0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'


declare @iPropertyObjectId int
select @iPropertyObjectId  = 0

    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   varchar(255)
    declare @vchSourceSafeINI varchar(255)
    declare @vchServerName    varchar(255)
    declare @vchDatabaseName  varchar(255)
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        if @iActionFlag = 1
        begin
            /* Procedure Can have up to three streams
            Drop Stream, Create Stream, GRANT stream */

            begin tran compile_all

            /* try to compile the streams */
            exec (@txStream1)
            if @@error <> 0 GOTO E_Compile_Fail

            exec (@txStream2)
            if @@error <> 0 GOTO E_Compile_Fail

            exec (@txStream3)
            if @@error <> 0 GOTO E_Compile_Fail
        end

        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
        if @iReturn <> 0 GOTO E_OAError

        if @iActionFlag = 1
        begin
            exec @iReturn = sp_OAMethod @iObjectId,
                                        'CheckIn_StoredProcedure',
                                        NULL,
                                        @sProjectName = @vchProjectName,
                                        @sSourceSafeINI = @vchSourceSafeINI,
                                        @sServerName = @vchServerName,
                                        @sDatabaseName = @vchDatabaseName,
                                        @sObjectName = @vchObjectName,
                                        @sComment = @vchComment,
                                        @sLoginName = @vchLoginName,
                                        @sPassword = @vchPassword,
                                        @iVCSFlags = @iVCSFlags,
                                        @iActionFlag = @iActionFlag,
                                        @sStream = @txStream2
        end
        else
        begin
            declare @iStreamObjectId int
            declare @iReturnValue int

            exec @iReturn = sp_OAGetProperty @iObjectId, 'GetStreamObject', @iStreamObjectId OUT
            if @iReturn <> 0 GOTO E_OAError

            select colid, text into #ProcLines
            from syscomments
            where id = object_id(@vchObjectName)
            order by colid

            declare @iCurProcLine int
            declare @iProcLines int
            select @iCurProcLine = 1
            select @iProcLines = (select count(*) from #ProcLines)
            while @iCurProcLine <= @iProcLines
            begin
                declare @pos int
                select @pos = 1
                declare @iCurLineSize int
                select @iCurLineSize = len((select text from #ProcLines where colid = @iCurProcLine))
                while @pos <= @iCurLineSize
                begin
                    declare @vchProcLinePiece varchar(255)
                    select @vchProcLinePiece = convert(varchar(255),
                        substring((select text from #ProcLines where colid = @iCurProcLine),
                                  @pos, 255 ))
                    exec @iReturn = sp_OAMethod @iStreamObjectId, 'AddStream', @iReturnValue OUT, @vchProcLinePiece
                    if @iReturn <> 0 GOTO E_OAError
                    select @pos = @pos + 255
                end
                select @iCurProcLine = @iCurProcLine + 1
            end
            drop table #ProcLines

            exec @iReturn = sp_OAMethod @iObjectId,
                                        'CheckIn_StoredProcedure',
                                        NULL,
                                        @sProjectName = @vchProjectName,
                                        @sSourceSafeINI = @vchSourceSafeINI,
                                        @sServerName = @vchServerName,
                                        @sDatabaseName = @vchDatabaseName,
                                        @sObjectName = @vchObjectName,
                                        @sComment = @vchComment,
                                        @sLoginName = @vchLoginName,
                                        @sPassword = @vchPassword,
                                        @iVCSFlags = @iVCSFlags,
                                        @iActionFlag = @iActionFlag,
                                        @sStream = ''
        end

        if @iReturn <> 0 GOTO E_OAError

        if @iActionFlag = 1
        begin
            commit tran compile_all
            if @@error <> 0 GOTO E_Compile_Fail
        end

    end

CleanUp:
    return

E_Compile_Fail:
    declare @lerror int
    select @lerror = @@error
    rollback tran compile_all
    RAISERROR (@lerror,16,-1)
    goto CleanUp

E_OAError:
    if @iActionFlag = 1 rollback tran compile_all
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_checkinobject_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_checkinobject_u
    @chObjectType  char(4),
    @vchObjectName nvarchar(255),
    @vchComment    nvarchar(255)='',
    @vchLoginName  nvarchar(255),
    @vchPassword   nvarchar(255)='',
    @iVCSFlags     int = 0,
    @iActionFlag   int = 0,   /* 0 => AddFile, 1 => CheckIn */
    @txStream1     Text = '', /* There is a bug that if items are NULL they do not pass to OLE servers */
    @txStream2     Text = '',
    @txStream3     Text = ''


as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId = 0

declare @VSSGUID nvarchar(100)
select @VSSGUID = N'SQLVersionControl.VCS_SQL'


declare @iPropertyObjectId int
select @iPropertyObjectId  = 0

    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   nvarchar(255)
    declare @vchSourceSafeINI nvarchar(255)
    declare @vchServerName    nvarchar(255)
    declare @vchDatabaseName  nvarchar(255)
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        if @iActionFlag = 1
        begin
            /* Procedure Can have up to three streams
            Drop Stream, Create Stream, GRANT stream */

            begin tran compile_all

            /* try to compile the streams */
            exec (@txStream1)
            if @@error <> 0 GOTO E_Compile_Fail

            exec (@txStream2)
            if @@error <> 0 GOTO E_Compile_Fail

            exec (@txStream3)
            if @@error <> 0 GOTO E_Compile_Fail
        end

        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
        if @iReturn <> 0 GOTO E_OAError

        if @iActionFlag = 1
        begin
            exec @iReturn = sp_OAMethod @iObjectId,
                                        N'CheckIn_StoredProcedure',
                                        NULL,
                                        @sProjectName = @vchProjectName,
                                        @sSourceSafeINI = @vchSourceSafeINI,
                                        @sServerName = @vchServerName,
                                        @sDatabaseName = @vchDatabaseName,
                                        @sObjectName = @vchObjectName,
                                        @sComment = @vchComment,
                                        @sLoginName = @vchLoginName,
                                        @sPassword = @vchPassword,
                                        @iVCSFlags = @iVCSFlags,
                                        @iActionFlag = @iActionFlag,
                                        @sStream = @txStream2
        end
        else
        begin
            declare @iStreamObjectId int
            declare @iReturnValue int

            exec @iReturn = sp_OAGetProperty @iObjectId, N'GetStreamObject', @iStreamObjectId OUT
            if @iReturn <> 0 GOTO E_OAError

            select colid, text into #ProcLines
            from syscomments
            where id = object_id(@vchObjectName)
            order by colid

            declare @iCurProcLine int
            declare @iProcLines int
            select @iCurProcLine = 1
            select @iProcLines = (select count(*) from #ProcLines)
            while @iCurProcLine <= @iProcLines
            begin
                declare @pos int
                select @pos = 1
                declare @iCurLineSize int
                select @iCurLineSize = len((select text from #ProcLines where colid = @iCurProcLine))
                while @pos <= @iCurLineSize
                begin
                    declare @vchProcLinePiece nvarchar(255)
                    select @vchProcLinePiece = convert(nvarchar(255),
                        substring((select text from #ProcLines where colid = @iCurProcLine),
                                  @pos, 255 ))
                    exec @iReturn = sp_OAMethod @iStreamObjectId, N'AddStream', @iReturnValue OUT, @vchProcLinePiece
                    if @iReturn <> 0 GOTO E_OAError
                    select @pos = @pos + 255
                end
                select @iCurProcLine = @iCurProcLine + 1
            end
            drop table #ProcLines

            exec @iReturn = sp_OAMethod @iObjectId,
                                        N'CheckIn_StoredProcedure',
                                        NULL,
                                        @sProjectName = @vchProjectName,
                                        @sSourceSafeINI = @vchSourceSafeINI,
                                        @sServerName = @vchServerName,
                                        @sDatabaseName = @vchDatabaseName,
                                        @sObjectName = @vchObjectName,
                                        @sComment = @vchComment,
                                        @sLoginName = @vchLoginName,
                                        @sPassword = @vchPassword,
                                        @iVCSFlags = @iVCSFlags,
                                        @iActionFlag = @iActionFlag,
                                        @sStream = ''
        end

        if @iReturn <> 0 GOTO E_OAError

        if @iActionFlag = 1
        begin
            commit tran compile_all
            if @@error <> 0 GOTO E_Compile_Fail
        end

    end

CleanUp:
    return

E_Compile_Fail:
    declare @lerror int
    select @lerror = @@error
    rollback tran compile_all
    RAISERROR (@lerror,16,-1)
    goto CleanUp

E_OAError:
    if @iActionFlag = 1 rollback tran compile_all
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_checkoutobject [SQL_STORED_PROCEDURE]
create proc dbo.dt_checkoutobject
    @chObjectType  char(4),
    @vchObjectName varchar(255),
    @vchComment    varchar(255),
    @vchLoginName  varchar(255),
    @vchPassword   varchar(255),
    @iVCSFlags     int = 0,
    @iActionFlag   int = 0/* 0 => Checkout, 1 => GetLatest, 2 => UndoCheckOut */

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

declare @iReturnValue int
select @iReturnValue = 0

declare @vchTempText varchar(255)

/* this is for our strings */
declare @iStreamObjectId int
select @iStreamObjectId = 0

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   varchar(255)
    declare @vchSourceSafeINI varchar(255)
    declare @vchServerName    varchar(255)
    declare @vchDatabaseName  varchar(255)
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        /* Procedure Can have up to three streams
           Drop Stream, Create Stream, GRANT stream */

        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAMethod @iObjectId,
                                    'CheckOut_StoredProcedure',
                                    NULL,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sObjectName = @vchObjectName,
                                    @sServerName = @vchServerName,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sComment = @vchComment,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword,
                                    @iVCSFlags = @iVCSFlags,
                                    @iActionFlag = @iActionFlag

        if @iReturn <> 0 GOTO E_OAError


        exec @iReturn = sp_OAGetProperty @iObjectId, 'GetStreamObject', @iStreamObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        create table #commenttext (id int identity, sourcecode varchar(255))


        select @vchTempText = 'STUB'
        while @vchTempText IS NOT NULL
        begin
            exec @iReturn = sp_OAMethod @iStreamObjectId, 'GetStream', @iReturnValue OUT, @vchTempText OUT
            if @iReturn <> 0 GOTO E_OAError

            if (@vchTempText IS NOT NULL) insert into #commenttext (sourcecode) select @vchTempText
        end

        select 'VCS'=sourcecode from #commenttext order by id
        select 'SQL'=text from syscomments where id = object_id(@vchObjectName) order by colid

    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.dt_checkoutobject_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_checkoutobject_u
    @chObjectType  char(4),
    @vchObjectName nvarchar(255),
    @vchComment    nvarchar(255),
    @vchLoginName  nvarchar(255),
    @vchPassword   nvarchar(255),
    @iVCSFlags     int = 0,
    @iActionFlag   int = 0/* 0 => Checkout, 1 => GetLatest, 2 => UndoCheckOut */

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID nvarchar(100)
select @VSSGUID = N'SQLVersionControl.VCS_SQL'

declare @iReturnValue int
select @iReturnValue = 0

declare @vchTempText nvarchar(255)

/* this is for our strings */
declare @iStreamObjectId int
select @iStreamObjectId = 0

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   nvarchar(255)
    declare @vchSourceSafeINI nvarchar(255)
    declare @vchServerName    nvarchar(255)
    declare @vchDatabaseName  nvarchar(255)
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        /* Procedure Can have up to three streams
           Drop Stream, Create Stream, GRANT stream */

        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAMethod @iObjectId,
                                    N'CheckOut_StoredProcedure',
                                    NULL,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sObjectName = @vchObjectName,
                                    @sServerName = @vchServerName,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sComment = @vchComment,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword,
                                    @iVCSFlags = @iVCSFlags,
                                    @iActionFlag = @iActionFlag

        if @iReturn <> 0 GOTO E_OAError


        exec @iReturn = sp_OAGetProperty @iObjectId, N'GetStreamObject', @iStreamObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        create table #commenttext (id int identity, sourcecode nvarchar(255))


        select @vchTempText = N'STUB'
        while @vchTempText IS NOT NULL
        begin
            exec @iReturn = sp_OAMethod @iStreamObjectId, N'GetStream', @iReturnValue OUT, @vchTempText OUT
            if @iReturn <> 0 GOTO E_OAError

            if (@vchTempText IS NOT NULL) insert into #commenttext (sourcecode) select @vchTempText
        end

        select N'VCS'=sourcecode from #commenttext order by id
        select N'SQL'=text from syscomments where id = object_id(@vchObjectName) order by colid

    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.dt_displayoaerror [SQL_STORED_PROCEDURE]
CREATE PROCEDURE dbo.dt_displayoaerror
    @iObject int,
    @iresult int
as

set nocount on

declare @vchOutput      varchar(255)
declare @hr             int
declare @vchSource      varchar(255)
declare @vchDescription varchar(255)

    exec @hr = sp_OAGetErrorInfo @iObject, @vchSource OUT, @vchDescription OUT

    select @vchOutput = @vchSource + ': ' + @vchDescription
    raiserror (@vchOutput,16,-1)

    return


GO

-- dbo.dt_displayoaerror_u [SQL_STORED_PROCEDURE]
CREATE PROCEDURE dbo.dt_displayoaerror_u
    @iObject int,
    @iresult int
as

set nocount on

declare @vchOutput      nvarchar(255)
declare @hr             int
declare @vchSource      nvarchar(255)
declare @vchDescription nvarchar(255)

    exec @hr = sp_OAGetErrorInfo @iObject, @vchSource OUT, @vchDescription OUT

    select @vchOutput = @vchSource + ': ' + @vchDescription
    raiserror (@vchOutput,16,-1)

    return


GO

-- dbo.dt_droppropertiesbyid [SQL_STORED_PROCEDURE]
/*
**	Drop one or all the associated properties of an object or an attribute 
**
**	dt_dropproperties objid, null or '' -- drop all properties of the object itself
**	dt_dropproperties objid, property -- drop the property
*/
create procedure dbo.dt_droppropertiesbyid
	@id int,
	@property varchar(64)
as
	set nocount on

	if (@property is null) or (@property = '')
		delete from dbo.dtproperties where objectid=@id
	else
		delete from dbo.dtproperties 
			where objectid=@id and property=@property


GO

-- dbo.dt_dropuserobjectbyid [SQL_STORED_PROCEDURE]
/*
**	Drop an object from the dbo.dtproperties table
*/
create procedure dbo.dt_dropuserobjectbyid
	@id int
as
	set nocount on
	delete from dbo.dtproperties where objectid=@id

GO

-- dbo.dt_generateansiname [SQL_STORED_PROCEDURE]
/* 
**	Generate an ansi name that is unique in the dtproperties.value column 
*/ 
create procedure dbo.dt_generateansiname(@name varchar(255) output) 
as 
	declare @prologue varchar(20) 
	declare @indexstring varchar(20) 
	declare @index integer 
 
	set @prologue = 'MSDT-A-' 
	set @index = 1 
 
	while 1 = 1 
	begin 
		set @indexstring = cast(@index as varchar(20)) 
		set @name = @prologue + @indexstring 
		if not exists (select value from dtproperties where value = @name) 
			break 
		 
		set @index = @index + 1 
 
		if (@index = 10000) 
			goto TooMany 
	end 
 
Leave: 
 
	return 
 
TooMany: 
 
	set @name = 'DIAGRAM' 
	goto Leave 

GO

-- dbo.dt_getobjwithprop [SQL_STORED_PROCEDURE]
/*
**	Retrieve the owner object(s) of a given property
*/
create procedure dbo.dt_getobjwithprop
	@property varchar(30),
	@value varchar(255)
as
	set nocount on

	if (@property is null) or (@property = '')
	begin
		raiserror('Must specify a property name.',-1,-1)
		return (1)
	end

	if (@value is null)
		select objectid id from dbo.dtproperties
			where property=@property

	else
		select objectid id from dbo.dtproperties
			where property=@property and value=@value

GO

-- dbo.dt_getobjwithprop_u [SQL_STORED_PROCEDURE]
/*
**	Retrieve the owner object(s) of a given property
*/
create procedure dbo.dt_getobjwithprop_u
	@property varchar(30),
	@uvalue nvarchar(255)
as
	set nocount on

	if (@property is null) or (@property = '')
	begin
		raiserror('Must specify a property name.',-1,-1)
		return (1)
	end

	if (@uvalue is null)
		select objectid id from dbo.dtproperties
			where property=@property

	else
		select objectid id from dbo.dtproperties
			where property=@property and uvalue=@uvalue

GO

-- dbo.dt_getpropertiesbyid [SQL_STORED_PROCEDURE]
/*
**	Retrieve properties by id's
**
**	dt_getproperties objid, null or '' -- retrieve all properties of the object itself
**	dt_getproperties objid, property -- retrieve the property specified
*/
create procedure dbo.dt_getpropertiesbyid
	@id int,
	@property varchar(64)
as
	set nocount on

	if (@property is null) or (@property = '')
		select property, version, value, lvalue
			from dbo.dtproperties
			where  @id=objectid
	else
		select property, version, value, lvalue
			from dbo.dtproperties
			where  @id=objectid and @property=property

GO

-- dbo.dt_getpropertiesbyid_u [SQL_STORED_PROCEDURE]
/*
**	Retrieve properties by id's
**
**	dt_getproperties objid, null or '' -- retrieve all properties of the object itself
**	dt_getproperties objid, property -- retrieve the property specified
*/
create procedure dbo.dt_getpropertiesbyid_u
	@id int,
	@property varchar(64)
as
	set nocount on

	if (@property is null) or (@property = '')
		select property, version, uvalue, lvalue
			from dbo.dtproperties
			where  @id=objectid
	else
		select property, version, uvalue, lvalue
			from dbo.dtproperties
			where  @id=objectid and @property=property

GO

-- dbo.dt_getpropertiesbyid_vcs [SQL_STORED_PROCEDURE]
create procedure dbo.dt_getpropertiesbyid_vcs
    @id       int,
    @property varchar(64),
    @value    varchar(255) = NULL OUT

as

    set nocount on

    select @value = (
        select value
                from dbo.dtproperties
                where @id=objectid and @property=property
                )


GO

-- dbo.dt_getpropertiesbyid_vcs_u [SQL_STORED_PROCEDURE]
create procedure dbo.dt_getpropertiesbyid_vcs_u
    @id       int,
    @property varchar(64),
    @value    nvarchar(255) = NULL OUT

as

    set nocount on

    select @value = (
        select uvalue
                from dbo.dtproperties
                where @id=objectid and @property=property
                )


GO

-- dbo.dt_isundersourcecontrol [SQL_STORED_PROCEDURE]
create proc dbo.dt_isundersourcecontrol
    @vchLoginName varchar(255) = '',
    @vchPassword  varchar(255) = '',
    @iWhoToo      int = 0 /* 0 => Just check project; 1 => get list of objs */

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId = 0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

declare @iReturnValue int
select @iReturnValue = 0

declare @iStreamObjectId int
select @iStreamObjectId   = 0

declare @vchTempText varchar(255)

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   varchar(255)
    declare @vchSourceSafeINI varchar(255)
    declare @vchServerName    varchar(255)
    declare @vchDatabaseName  varchar(255)
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if (@vchProjectName IS NULL) or (@vchSourceSafeINI  IS NULL) or (@vchServerName IS NULL) or (@vchDatabaseName IS NULL)
    begin
        RAISERROR('Not Under Source Control',16,-1)
        return
    end

    if @iWhoToo = 1
    begin

        /* Get List of Procs in the project */
        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAMethod @iObjectId,
                                    'GetListOfObjects',
                                    NULL,
                                    @vchProjectName,
                                    @vchSourceSafeINI,
                                    @vchServerName,
                                    @vchDatabaseName,
                                    @vchLoginName,
                                    @vchPassword

        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAGetProperty @iObjectId, 'GetStreamObject', @iStreamObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        create table #ObjectList (id int identity, vchObjectlist varchar(255))

        select @vchTempText = 'STUB'
        while @vchTempText IS NOT NULL
        begin
            exec @iReturn = sp_OAMethod @iStreamObjectId, 'GetStream', @iReturnValue OUT, @vchTempText OUT
            if @iReturn <> 0 GOTO E_OAError

            if (@vchTempText IS NOT NULL) insert into #ObjectList (vchObjectlist ) select @vchTempText
        end

        select vchObjectlist from #ObjectList order by id
    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_isundersourcecontrol_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_isundersourcecontrol_u
    @vchLoginName nvarchar(255) = '',
    @vchPassword  nvarchar(255) = '',
    @iWhoToo      int = 0 /* 0 => Just check project; 1 => get list of objs */

as

	set nocount on

	declare @iReturn int
	declare @iObjectId int
	select @iObjectId = 0

	declare @VSSGUID nvarchar(100)
	select @VSSGUID = N'SQLVersionControl.VCS_SQL'

	declare @iReturnValue int
	select @iReturnValue = 0

	declare @iStreamObjectId int
	select @iStreamObjectId   = 0

	declare @vchTempText nvarchar(255)

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   nvarchar(255)
    declare @vchSourceSafeINI nvarchar(255)
    declare @vchServerName    nvarchar(255)
    declare @vchDatabaseName  nvarchar(255)
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if (@vchProjectName IS NULL) or (@vchSourceSafeINI  IS NULL) or (@vchServerName IS NULL) or (@vchDatabaseName IS NULL)
    begin
        RAISERROR(N'Not Under Source Control',16,-1)
        return
    end

    if @iWhoToo = 1
    begin

        /* Get List of Procs in the project */
        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAMethod @iObjectId,
                                    N'GetListOfObjects',
                                    NULL,
                                    @vchProjectName,
                                    @vchSourceSafeINI,
                                    @vchServerName,
                                    @vchDatabaseName,
                                    @vchLoginName,
                                    @vchPassword

        if @iReturn <> 0 GOTO E_OAError

        exec @iReturn = sp_OAGetProperty @iObjectId, N'GetStreamObject', @iStreamObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        create table #ObjectList (id int identity, vchObjectlist nvarchar(255))

        select @vchTempText = N'STUB'
        while @vchTempText IS NOT NULL
        begin
            exec @iReturn = sp_OAMethod @iStreamObjectId, N'GetStream', @iReturnValue OUT, @vchTempText OUT
            if @iReturn <> 0 GOTO E_OAError

            if (@vchTempText IS NOT NULL) insert into #ObjectList (vchObjectlist ) select @vchTempText
        end

        select vchObjectlist from #ObjectList order by id
    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    goto CleanUp



GO

-- dbo.dt_removefromsourcecontrol [SQL_STORED_PROCEDURE]
create procedure dbo.dt_removefromsourcecontrol

as

    set nocount on

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    exec dbo.dt_droppropertiesbyid @iPropertyObjectId, null

    /* -1 is returned by dt_droppopertiesbyid */
    if @@error <> 0 and @@error <> -1 return 1

    return 0



GO

-- dbo.dt_setpropertybyid [SQL_STORED_PROCEDURE]
/*
**	If the property already exists, reset the value; otherwise add property
**		id -- the id in sysobjects of the object
**		property -- the name of the property
**		value -- the text value of the property
**		lvalue -- the binary value of the property (image)
*/
create procedure dbo.dt_setpropertybyid
	@id int,
	@property varchar(64),
	@value varchar(255),
	@lvalue image
as
	set nocount on
	declare @uvalue nvarchar(255) 
	set @uvalue = convert(nvarchar(255), @value) 
	if exists (select * from dbo.dtproperties 
			where objectid=@id and property=@property)
	begin
		--
		-- bump the version count for this row as we update it
		--
		update dbo.dtproperties set value=@value, uvalue=@uvalue, lvalue=@lvalue, version=version+1
			where objectid=@id and property=@property
	end
	else
	begin
		--
		-- version count is auto-set to 0 on initial insert
		--
		insert dbo.dtproperties (property, objectid, value, uvalue, lvalue)
			values (@property, @id, @value, @uvalue, @lvalue)
	end


GO

-- dbo.dt_setpropertybyid_u [SQL_STORED_PROCEDURE]
/*
**	If the property already exists, reset the value; otherwise add property
**		id -- the id in sysobjects of the object
**		property -- the name of the property
**		uvalue -- the text value of the property
**		lvalue -- the binary value of the property (image)
*/
create procedure dbo.dt_setpropertybyid_u
	@id int,
	@property varchar(64),
	@uvalue nvarchar(255),
	@lvalue image
as
	set nocount on
	-- 
	-- If we are writing the name property, find the ansi equivalent. 
	-- If there is no lossless translation, generate an ansi name. 
	-- 
	declare @avalue varchar(255) 
	set @avalue = null 
	if (@uvalue is not null) 
	begin 
		if (convert(nvarchar(255), convert(varchar(255), @uvalue)) = @uvalue) 
		begin 
			set @avalue = convert(varchar(255), @uvalue) 
		end 
		else 
		begin 
			if 'DtgSchemaNAME' = @property 
			begin 
				exec dbo.dt_generateansiname @avalue output 
			end 
		end 
	end 
	if exists (select * from dbo.dtproperties 
			where objectid=@id and property=@property)
	begin
		--
		-- bump the version count for this row as we update it
		--
		update dbo.dtproperties set value=@avalue, uvalue=@uvalue, lvalue=@lvalue, version=version+1
			where objectid=@id and property=@property
	end
	else
	begin
		--
		-- version count is auto-set to 0 on initial insert
		--
		insert dbo.dtproperties (property, objectid, value, uvalue, lvalue)
			values (@property, @id, @avalue, @uvalue, @lvalue)
	end

GO

-- dbo.dt_validateloginparams [SQL_STORED_PROCEDURE]
create proc dbo.dt_validateloginparams
    @vchLoginName  varchar(255),
    @vchPassword   varchar(255)
as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchSourceSafeINI varchar(255)
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT

    exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
    if @iReturn <> 0 GOTO E_OAError

    exec @iReturn = sp_OAMethod @iObjectId,
                                'ValidateLoginParams',
                                NULL,
                                @sSourceSafeINI = @vchSourceSafeINI,
                                @sLoginName = @vchLoginName,
                                @sPassword = @vchPassword
    if @iReturn <> 0 GOTO E_OAError

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.dt_validateloginparams_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_validateloginparams_u
    @vchLoginName  nvarchar(255),
    @vchPassword   nvarchar(255)
as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID nvarchar(100)
select @VSSGUID = N'SQLVersionControl.VCS_SQL'

    declare @iPropertyObjectId int
    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchSourceSafeINI nvarchar(255)
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT

    exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
    if @iReturn <> 0 GOTO E_OAError

    exec @iReturn = sp_OAMethod @iObjectId,
                                N'ValidateLoginParams',
                                NULL,
                                @sSourceSafeINI = @vchSourceSafeINI,
                                @sLoginName = @vchLoginName,
                                @sPassword = @vchPassword
    if @iReturn <> 0 GOTO E_OAError

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.dt_vcsenabled [SQL_STORED_PROCEDURE]
create proc dbo.dt_vcsenabled

as

set nocount on

declare @iObjectId int
select @iObjectId = 0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

    declare @iReturn int
    exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT
    if @iReturn <> 0 raiserror('', 16, -1) /* Can't Load Helper DLLC */



GO

-- dbo.dt_verstamp006 [SQL_STORED_PROCEDURE]
/*
**	This procedure returns the version number of the stored
**    procedures used by the Microsoft Visual Database Tools.
**    Current version is 7.0.00.
*/
create procedure dbo.dt_verstamp006
as
	select 7000

GO

-- dbo.dt_whocheckedout [SQL_STORED_PROCEDURE]
create proc dbo.dt_whocheckedout
        @chObjectType  char(4),
        @vchObjectName varchar(255),
        @vchLoginName  varchar(255),
        @vchPassword   varchar(255)

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID varchar(100)
select @VSSGUID = 'SQLVersionControl.VCS_SQL'

    declare @iPropertyObjectId int

    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   varchar(255)
    declare @vchSourceSafeINI varchar(255)
    declare @vchServerName    varchar(255)
    declare @vchDatabaseName  varchar(255)
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        declare @vchReturnValue varchar(255)
        select @vchReturnValue = ''

        exec @iReturn = sp_OAMethod @iObjectId,
                                    'WhoCheckedOut',
                                    @vchReturnValue OUT,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sObjectName = @vchObjectName,
                                    @sServerName = @vchServerName,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword

        if @iReturn <> 0 GOTO E_OAError

        select @vchReturnValue

    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.dt_whocheckedout_u [SQL_STORED_PROCEDURE]
create proc dbo.dt_whocheckedout_u
        @chObjectType  char(4),
        @vchObjectName nvarchar(255),
        @vchLoginName  nvarchar(255),
        @vchPassword   nvarchar(255)

as

set nocount on

declare @iReturn int
declare @iObjectId int
select @iObjectId =0

declare @VSSGUID nvarchar(100)
select @VSSGUID = N'SQLVersionControl.VCS_SQL'

    declare @iPropertyObjectId int

    select @iPropertyObjectId = (select objectid from dbo.dtproperties where property = 'VCSProjectID')

    declare @vchProjectName   nvarchar(255)
    declare @vchSourceSafeINI nvarchar(255)
    declare @vchServerName    nvarchar(255)
    declare @vchDatabaseName  nvarchar(255)
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSProject',       @vchProjectName   OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSourceSafeINI', @vchSourceSafeINI OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLServer',     @vchServerName    OUT
    exec dbo.dt_getpropertiesbyid_vcs_u @iPropertyObjectId, 'VCSSQLDatabase',   @vchDatabaseName  OUT

    if @chObjectType = 'PROC'
    begin
        exec @iReturn = sp_OACreate @VSSGUID, @iObjectId OUT

        if @iReturn <> 0 GOTO E_OAError

        declare @vchReturnValue nvarchar(255)
        select @vchReturnValue = ''

        exec @iReturn = sp_OAMethod @iObjectId,
                                    N'WhoCheckedOut',
                                    @vchReturnValue OUT,
                                    @sProjectName = @vchProjectName,
                                    @sSourceSafeINI = @vchSourceSafeINI,
                                    @sObjectName = @vchObjectName,
                                    @sServerName = @vchServerName,
                                    @sDatabaseName = @vchDatabaseName,
                                    @sLoginName = @vchLoginName,
                                    @sPassword = @vchPassword

        if @iReturn <> 0 GOTO E_OAError

        select @vchReturnValue

    end

CleanUp:
    return

E_OAError:
    exec dbo.dt_displayoaerror_u @iObjectId, @iReturn
    GOTO CleanUp



GO

-- dbo.GetAddressBufferData [SQL_STORED_PROCEDURE]





CREATE      PROCEDURE dbo.GetAddressBufferData
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT  TOP 1 *
FROM    AddressBuffer 
ORDER BY CreatedDate DESC



SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetAddressList [SQL_STORED_PROCEDURE]





CREATE      PROCEDURE dbo.GetAddressList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT Min(LocationId) AS LocationId, (L1.Address + ' ' + L1.Suburb + ' ' + L1.State + ' ' + L1.PostCode) AS Address FROM Location L1
GROUP BY (L1.Address + ' ' + L1.Suburb + ' ' + L1.State + ' ' + L1.PostCode)
ORDER BY (L1.Address + ' ' + L1.Suburb + ' ' + L1.State + ' ' + L1.PostCode)

SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN  







GO

-- dbo.GetContractByLocation [SQL_STORED_PROCEDURE]




CREATE    PROCEDURE dbo.GetContractByLocation
       	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    Location
		WHERE   LocationId= @LocationId)	

	BEGIN 

		SELECT C.ContractId, CONVERT(varchar, C.ContractDate, 103) AS ContractDate, 
			(CONVERT(varchar, C.ContractId) + ' - ' + TE.FirstName + ' ' + TE.LastName)  AS TenantName, S.StatusName,
			C.RentAmount, C.LeasePeriod, C.LeaseStartDate, C.LeaseEndDate
		FROM    Contract C INNER JOIN [Tenant] TE ON C.TenantId = TE.TenantId
		INNER JOIN ContractStatus S ON C.StatusId = S.StatusId
		WHERE   C.LocationId= @LocationId 
		
		ORDER BY C.ContractId DESC

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetContractData [SQL_STORED_PROCEDURE]







/****** Object:  Stored Procedure dbo.GetLocationData    Script Date: 5/09/2008 5:22:13 PM ******/

CREATE		PROCEDURE dbo.GetContractData
	@ContractId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[Contract]
		WHERE	ContractId = @ContractId )	

	BEGIN 

		SELECT C.*, T.FirstName + ' ' + T.LastName AS TenantName, 
			PM.PaymentMethodName, PIL.PaymentIntervalName
		FROM    [Contract]  C LEFT JOIN [Tenant] T 
		ON C.TenantId = T.TenantId
		INNER JOIN [PaymentMethod] PM ON T.PaymentMethodId = PM.PaymentMethodId
		INNER JOIN [PaymentInterval] PIL ON C.PaymentIntervalId = PIL.PaymentIntervalId
		WHERE   C.ContractId = @ContractId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN





GO

-- dbo.GetContractDataByLocation [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.GetContractDataByLocation    Script Date: 5/09/2008 5:22:11 PM ******/


CREATE     PROCEDURE dbo.GetContractDataByLocation
	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	Contract
		WHERE	LocationId = @LocationId AND Active = 1	)

	BEGIN 

		SELECT  *
		FROM    Contract
		WHERE	LocationId = @LocationId AND Active = 1
	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN







GO

-- dbo.GetContractIdActiveByLocation [SQL_STORED_PROCEDURE]









/****** Object:  Stored Procedure dbo.GetContractByLocation    Script Date: 5/09/2008 5:22:16 PM ******/

CREATE          PROCEDURE dbo.GetContractIdActiveByLocation
	@LocationId		int,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

IF EXISTS (	SELECT 	1
		FROM    Contract 
		WHERE LocationId = @LocationId AND Active = 1		)

	SELECT ContractId
	FROM    Contract 
	WHERE LocationId = @LocationId AND Active = 1
ELSE
	SELECT 0 AS ContractId

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN







GO

-- dbo.GetContractStatusName [SQL_STORED_PROCEDURE]




CREATE    PROCEDURE dbo.GetContractStatusName
	@StatusId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	ContractStatus
		WHERE	StatusId = @StatusId )	

	BEGIN 

		SELECT  	StatusName
		FROM    	ContractStatus
		WHERE   	StatusId  = @StatusId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.GetControlDirective [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.dsGetControlDirective    Script Date: 5/09/2008 5:22:12 PM ******/

CREATE    PROCEDURE dbo.GetControlDirective
	@RoleId		int,
	@ObjectType	varchar(50),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	Directive
		WHERE	RoleId = @RoleId )	

	BEGIN 

		SELECT  	ObjectName
		FROM    	Directive
		WHERE   	ObjectType  = @ObjectType
		AND		RoleId = @RoleId
		AND		Permission = 'D'

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetFileByLocation [SQL_STORED_PROCEDURE]





CREATE    PROCEDURE dbo.GetFileByLocation
       	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    [File]
		WHERE   LocationId= @LocationId)	

  BEGIN 

		SELECT *,(U.FirstName + ' ' + U.LastName)  AS OperatorName
		FROM    [File] F INNER JOIN [User] U ON F.UploadedBy = U.UserId
		WHERE   LocationId = @LocationId 
		ORDER BY DateUploaded DESC

  END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN



GO

-- dbo.GetFileByTenant [SQL_STORED_PROCEDURE]





CREATE    PROCEDURE dbo.GetFileByTenant
       	@TenantId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    [File]
		WHERE   TenantId= @TenantId)	

  BEGIN 

		SELECT *,(U.FirstName + ' ' + U.LastName)  AS OperatorName
		FROM    [File] F INNER JOIN [User] U ON F.UploadedBy = U.UserId
		WHERE   TenantId = @TenantId 
		ORDER BY DateUploaded DESC

  END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN



GO

-- dbo.GetHistoryByLocation [SQL_STORED_PROCEDURE]





CREATE     PROCEDURE dbo.GetHistoryByLocation
       	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    Location
		WHERE   LocationId= @LocationId)	

	BEGIN 

		SELECT TOP 30 N.NoteText, CONVERT(varchar, N.CreatedDate, 103) AS CreatedDate, (O.FirstName + ' ' + O.LastName)  AS CreatedBy
		FROM    Note N INNER JOIN [User] O ON N.CreatedBy = O.UserId
		WHERE   LocationId= @LocationId 
		ORDER BY N.NoteId DESC

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetHistoryByTenant [SQL_STORED_PROCEDURE]






CREATE      PROCEDURE dbo.GetHistoryByTenant
       	@TenantId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    Tenant
		WHERE   TenantId= TenantId)	

	BEGIN 

		SELECT TOP 30 N.NoteText, CONVERT(varchar, N.CreatedDate, 103) AS CreatedDate, (O.FirstName + ' ' + O.LastName)  AS CreatedBy
		FROM    Note N INNER JOIN [User] O ON N.CreatedBy = O.UserId
		WHERE   TenantId= @TenantId 
		ORDER BY N.NoteId DESC

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetHMenuItems [SQL_STORED_PROCEDURE]









CREATE     PROCEDURE [dbo].[GetHMenuItems]
	@Output	varchar(100)	OUTPUT
AS


DECLARE @Error 		int

	SELECT * FROM HMenuItems WHERE Active = 1 ORDER BY HMenuId

SET @Error = @@ERROR


IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN







GO

-- dbo.GetLastContractPrevNumOfDays [SQL_STORED_PROCEDURE]










CREATE		PROCEDURE dbo.GetLastContractPrevNumOfDays
	@ContractId		int,
	@Output		varchar(100)	OUTPUT
	
AS

SET DATEFORMAT dmy

DECLARE @Error int
DECLARE @FromDate 	varchar(10)
DECLARE @ToDate	varchar(10)
DECLARE @NumOfDays	int

SET 	@Error = 0
SET 	@Output = 'Success'

SET	@NumOfDays = 0

IF EXISTS ( 	SELECT 	1
		FROM	[RentPayment]
		WHERE	ContractId = @ContractId )	

  BEGIN 

	SET @FromDate = (
		SELECT TOP 1 SUBSTRING([Description],7,10)
		FROM RentPayment 
		WHERE ContractId = @ContractId 
		ORDER BY PaymentOrder DESC
	)

	SET @ToDate = (
		SELECT TOP 1 SUBSTRING([Description],20,10) 
		FROM RentPayment 
		WHERE ContractId = @ContractId 
		ORDER BY PaymentOrder DESC
	)

	IF ( ISDATE(@FromDate) = 1 AND ISDATE(@ToDate) = 1 )
	  BEGIN
		SET @NumOfDays = CONVERT(int, CAST(@ToDate AS datetime) - CAST(@FromDate AS datetime) + 1)
	  END

	SELECT @NumOfDays AS NumOfDays	-- RETURN 0 when something wrong in the date

	RETURN
  END

ELSE 

  BEGIN
	SET @Output = 'No record found'
	GOTO ERR_EXIT
  END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.GetLocationByRoomAddress [SQL_STORED_PROCEDURE]






CREATE               PROCEDURE [dbo].[GetLocationByRoomAddress]
	@RoomNum			varchar(5),
	@Address			varchar(100),
	@Suburb			varchar(50),
	@PostCode			varchar(10),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

SET DATEFORMAT dmy
  BEGIN 
	SELECT * FROM [Location]
	WHERE RoomNum = @RoomNum
	AND Address = @Address
	AND Suburb = @Suburb
	AND PostCode = @PostCode
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.GetLocationData [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.GetLocationData    Script Date: 5/09/2008 5:22:13 PM ******/

CREATE     PROCEDURE dbo.GetLocationData
	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[Location]
		WHERE	LocationId = @LocationId )	

	BEGIN 

		SELECT *
		FROM    [Location]
		WHERE   LocationId= @LocationId 

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN


GO

-- dbo.GetLocations [SQL_STORED_PROCEDURE]













CREATE         PROCEDURE [dbo].[GetLocations]
	@Address	varchar(100),
	@RoomNum	varchar(5),
	@Suburb	varchar(50),
	@State		varchar(20),
	@PostCode	varchar(10),
	@Status 	int,
	@NAD		varchar(10),
	@Output	varchar(100)	OUTPUT

AS


DECLARE @Error 		int
DECLARE @SELECT		varchar(500)
DECLARE @WHERE		varchar(400)
DECLARE @ORDER		varchar(200)


SET DATEFORMAT dmy
SET 	@Error = 0
SET	@SELECT = 'SELECT L.LocationId, L.Address, L.RoomNum, ( CONVERT(varchar,L.RoomNum) + ''/'' + L.Address + '' '' + L.Suburb ) AS FullAddress, 
			( LTRIM(RTRIM(T.FirstName + '' '' + T.LastName)) ) AS TenantName, S.StatusName, 
			L.TenantId, L.Charges, L.NextAction, L.NextActionDate, L.LeaseEndDate FROM Location L 
			INNER JOIN Tenant T ON L.TenantId = T.TenantId
			INNER JOIN LocationStatus S ON L.StatusId = S.StatusId'
SET 	@WHERE = ''
SET 	@ORDER = ' ORDER BY L.Address, L.RoomNum'
SET 	@Output = 'Success'

IF @Address <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.Address LIKE ''%' + @Address + '%'' AND'
	END

IF @RoomNum <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.RoomNum LIKE ''%' + @RoomNum + '%'' AND'
	END

IF @Suburb <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.Suburb LIKE ''%' + @Suburb + '%'' AND'
	END

IF @State <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.State LIKE ''%' + @State + '%'' AND'
	END

IF @PostCode <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.PostCode LIKE ''%' + @PostCode + '%'' AND'
	END

IF @Status = -1
	BEGIN
		SET @WHERE = @WHERE + ' (L.StatusId = 1 OR L.StatusId = 2) AND' 
	END
ELSE
IF @Status <> 0 
	BEGIN
		SET @WHERE = @WHERE + ' L.StatusId = ' + CONVERT(varchar,@Status) + ' AND'
	END

IF @NAD <> ''
	BEGIN
		SET @WHERE = @WHERE + ' L.NextActionDate = ''' + @NAD + ''' AND'
	END

IF @WHERE <> ''
	BEGIN
		SET @WHERE = ' WHERE ' + @WHERE
		SET @WHERE = LEFT(@WHERE, LEN(@WHERE)-4)
	END

EXECUTE (
@SELECT + @WHERE + @ORDER
)

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.GetLocationStatusList [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetLocationStatusList    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE    PROCEDURE dbo.GetLocationStatusList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT  StatusId,
	StatusName 
FROM    LocationStatus
ORDER BY StatusName

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetLocationStatusName [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetLocationStatusName    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE   PROCEDURE dbo.GetLocationStatusName
	@StatusId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	LocationStatus
		WHERE	StatusId = @StatusId )	

	BEGIN 

		SELECT  	StatusName
		FROM    	LocationStatus
		WHERE   	StatusId  = @StatusId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetManifestCategoryList [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetManifestCategoryList    Script Date: 5/09/2008 5:22:16 PM ******/






CREATE   PROCEDURE dbo.GetManifestCategoryList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT ManifestCategoryId, ManifestCategory FROM ManifestCategory


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetManifestList [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetManifestList    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE   PROCEDURE dbo.GetManifestList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT    M.ManifestId, M.ManifestCategoryId, C.ManifestCategory, 
                      V.VersionName, M.Content
FROM         Manifest M INNER JOIN
                      ManifestCategory C ON M.ManifestCategoryId = C.ManifestCategoryId INNER JOIN
                      ManifestVersion V ON M.VersionId = V.VersionId
WHERE     (V.Release = 1)
ORDER BY V.VersionName DESC, M.ManifestCategoryId, V.CreatedDate

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetManifestVersionLatest [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetManifestVersionList    Script Date: 5/09/2008 5:22:16 PM ******/






CREATE    PROCEDURE dbo.GetManifestVersionLatest
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT TOP 1 VersionId, VersionName from ManifestVersion
ORDER BY VersionId DESC


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN





GO

-- dbo.GetManifestVersionList [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetManifestVersionList    Script Date: 5/09/2008 5:22:16 PM ******/






CREATE   PROCEDURE dbo.GetManifestVersionList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT VersionId, VersionName from ManifestVersion
ORDER BY VersionId DESC


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetNextContractId [SQL_STORED_PROCEDURE]






CREATE        PROCEDURE dbo.GetNextContractId
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error			int

DECLARE @ContractId 		int

SET @ContractId = (
		SELECT ISNULL(max(Contractid),0)+1 AS ContractId 
		FROM Contract
	)

SELECT @ContractId AS ContractId


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


ERR_EXIT:









GO

-- dbo.GetPageDirective [SQL_STORED_PROCEDURE]



CREATE   PROCEDURE dbo.GetPageDirective
	@RoleId		int,
	@ObjectName	varchar(50),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	Directive
		WHERE	RoleId = @RoleId )	

	BEGIN 

		SELECT  	Permission
		FROM    	Directive
		WHERE   	ObjectName  = @ObjectName
		AND		RoleId = @RoleId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN



GO

-- dbo.GetParameterValue [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.GetParameterValue    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE     PROCEDURE dbo.GetParameterValue
	@ParameterName	varchar(20),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	Parameter
		WHERE	ParameterName = @ParameterName )	

	BEGIN 

		SELECT  	ParameterValue
		FROM    	Parameter
		WHERE   	ParameterName  = @ParameterName

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  







GO

-- dbo.GetPaymentIntervalList [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetPaymentIntervalList    Script Date: 5/09/2008 5:22:16 PM ******/

CREATE   PROCEDURE dbo.GetPaymentIntervalList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT 	*
FROM    PaymentInterval


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetPaymentIntervalName [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetPaymentIntervalName    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE   PROCEDURE dbo.GetPaymentIntervalName
	@PaymentIntervalId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	PaymentInterval
		WHERE	PaymentIntervalId = @PaymentIntervalId )	

	BEGIN 

		SELECT  	PaymentIntervalName
		FROM    	PaymentInterval
		WHERE   	PaymentIntervalId  = @PaymentIntervalId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  





GO

-- dbo.GetPaymentIntervalQuantity [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetPaymentIntervalQuantity    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE    PROCEDURE dbo.GetPaymentIntervalQuantity
	@PaymentIntervalId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	PaymentInterval
		WHERE	PaymentIntervalId = @PaymentIntervalId )	

	BEGIN 

		SELECT  	Quantity
		FROM    	PaymentInterval
		WHERE   	PaymentIntervalId  = @PaymentIntervalId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  






GO

-- dbo.GetPaymentIntervalUnit [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetPaymentIntervalUnit    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE    PROCEDURE dbo.GetPaymentIntervalUnit
	@PaymentIntervalId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	PaymentInterval
		WHERE	PaymentIntervalId = @PaymentIntervalId )	

	BEGIN 

		SELECT  	Unit
		FROM    	PaymentInterval
		WHERE   	PaymentIntervalId  = @PaymentIntervalId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  






GO

-- dbo.GetPaymentMethodList [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetPaymentMethodList    Script Date: 5/09/2008 5:22:16 PM ******/

CREATE    PROCEDURE dbo.GetPaymentMethodList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT 	*
FROM    PaymentMethod


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN

GO

-- dbo.GetPaymentMethodName [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetPaymentMethodName    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE    PROCEDURE dbo.GetPaymentMethodName
	@PaymentMethodId	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	PaymentMethod
		WHERE	PaymentMethodId = @PaymentMethodId )	

	BEGIN 

		SELECT  	PaymentMethodName
		FROM    	PaymentMethod
		WHERE   	PaymentMethodId  = @PaymentMethodId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  






GO

-- dbo.GetRentPaymentByContract [SQL_STORED_PROCEDURE]










CREATE		PROCEDURE dbo.GetRentPaymentByContract
	@ContractId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[RentPayment]
		WHERE	ContractId = @ContractId )	

	BEGIN 

		SELECT * FROM    [RentPayment]  
		WHERE   ContractId = @ContractId 
		ORDER BY PaymentOrder

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN






GO

-- dbo.GetRentPaymentListByRentCollectionDate [SQL_STORED_PROCEDURE]





CREATE        PROCEDURE dbo.GetRentPaymentListByRentCollectionDate
	@RentCollectionDate	datetime,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT R.RentPaymentId, CONVERT(varchar, R.DueDate,103) + ' | ' + 
	CONVERT(varchar, R.Amount) + ' | ' + Description + ' | ' + T.FirstName + ' | ' +
	L.RoomNum + '/' + L.Address + ' | ' + 
	CONVERT(varchar, R.ContractId) + '-' + CONVERT(varchar, R.PaymentOrder) AS RentPaymentDetails
	FROM RentPayment R 
	INNER JOIN Tenant T ON R.TenantId = T.TenantId 
	INNER JOIN Location L ON R.LocationId = L.LocationId
	INNER JOIN Contract C ON R.ContractId = C.ContractId
	WHERE R.DueDate <= @RentCollectionDate AND Type = 'R' 
	AND R.PaidDate IS NULL AND C.Active = 1

SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetRentPaymentMaintenanceByContract [SQL_STORED_PROCEDURE]










CREATE		PROCEDURE dbo.GetRentPaymentMaintenanceByContract
	@ContractId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[RentPayment]
		WHERE	ContractId = @ContractId )	

	BEGIN 

		SELECT RentPaymentId, DueDate, [Description], Amount 
		FROM    [RentPayment]  
		WHERE   ContractId = @ContractId 
		ORDER BY PaymentOrder

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN






GO

-- dbo.GetRentPaymentReceipt [SQL_STORED_PROCEDURE]










CREATE        PROCEDURE dbo.GetRentPaymentReceipt
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'


SELECT R.RentPaymentId, CONVERT(varchar, R.ContractId) + '-' + CONVERT(varchar, R.PaymentOrder) AS ReceiptId, 
R.Description, R.Amount, CONVERT(varchar, R.DueDate,103) AS DueDate,  
T.FirstName + ' ' + T.LastName AS TenantName,
L.RoomNum + '/' + L.Address + ' ' + L.Suburb AS Address
FROM RentPayment R 
INNER JOIN Tenant T ON R.TenantId = T.TenantId 
INNER JOIN Location L ON R.LocationId = L.LocationId
INNER JOIN RentReceiptBuffer RB ON R.RentPaymentId = RB.RentPaymentId

SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetRoleList [SQL_STORED_PROCEDURE]




CREATE     PROCEDURE dbo.GetRoleList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT  RoleId, RoleName
FROM    Role
ORDER BY RoleName


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  






GO

-- dbo.GetRoleName [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetRoleName    Script Date: 5/09/2008 5:22:18 PM ******/

CREATE   PROCEDURE dbo.GetRoleName
        	@RoleId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	Role
		WHERE	RoleId = @RoleId )	

	BEGIN 

		SELECT  	RoleName
		FROM    	Role
		WHERE   	RoleId  = @RoleId

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN


GO

-- dbo.GetTenantData [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.GetTenantData    Script Date: 5/09/2008 5:22:13 PM ******/

CREATE     PROCEDURE dbo.GetTenantData
	@TenantId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[Tenant]
		WHERE	TenantId = @TenantId )	

	BEGIN 

		SELECT *
		FROM    [Tenant]
		WHERE   TenantId= @TenantId 

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN


GO

-- dbo.GetTenantList [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.GetTenantList    Script Date: 5/09/2008 5:22:16 PM ******/



CREATE    PROCEDURE dbo.GetTenantList
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

SELECT  TenantId, FirstName + ' ' + LastName AS TenantName 
	FROM    Tenant
	WHERE Status = 1 AND LocationId = 0
	ORDER BY TenantId

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN  






GO

-- dbo.GetTenants [SQL_STORED_PROCEDURE]











CREATE       PROCEDURE [dbo].[GetTenants]
	@FirstName	varchar(50),
	@LastName	varchar(50),
	@DateOfBirth	varchar(10),
	@MobilePhone	varchar(20),
	@WorkPhone	varchar(20),
	@Status 	varchar(20),
	@Output	varchar(100)	OUTPUT

AS


DECLARE @Error 		int
DECLARE @SELECT		varchar(1000)
DECLARE @WHERE		varchar(400)
DECLARE @ORDER		varchar(200)


SET DATEFORMAT dmy
SET 	@Error = 0
SET	@SELECT = 'SELECT T.TenantId, T.DateOfBirth, (T.FirstName + '' '' + T.LastName) AS FullName,
		T.ContractDate, T.LeaseStartDate, T.LeaseEndDate, 
		CASE WHEN  L.TenantId IS NULL THEN ''No Address'' 
		ELSE ( CONVERT(varchar,L.RoomNum) + ''/'' + L.Address + '' '' + L.Suburb ) END AS FullAddress, 
		L.LocationId
		FROM Tenant T LEFT OUTER JOIN (
			SELECT TenantId, MIN(LocationId) AS LocationId FROM Location GROUP BY TenantId
		) AS LS ON T.TenantId = LS.TenantId
		LEFT OUTER JOIN Location L ON L.LocationId = LS.LocationId '
SET 	@WHERE = ''
SET 	@ORDER = ' ORDER BY FullName'
SET 	@Output = 'Success'

IF @FirstName <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.FirstName LIKE ''%' + @FirstName + '%'' AND'
	END

IF @LastName <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.LastName LIKE ''%' + @LastName + '%'' AND'
	END

IF @DateOfBirth <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.DateOfBirth = ''' + @DateOfBirth + ''' AND'
	END

IF @MobilePhone <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.MobilePhone LIKE ''%' + @MobilePhone + '%'' AND'
	END

IF @WorkPhone <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.WorkPhone LIKE ''%' + @WorkPhone + '%'' AND'
	END

IF @Status <> ''
	BEGIN
		SET @WHERE = @WHERE + ' T.Status = ' + CONVERT(varchar,@Status) + ' AND'
	END


IF @WHERE <> ''
	BEGIN
		SET @WHERE = ' WHERE' + @WHERE
		SET @WHERE = LEFT(@WHERE, LEN(@WHERE)-4)
	END


EXECUTE (
@SELECT + @WHERE 
)

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.GetTransactionByLocation [SQL_STORED_PROCEDURE]





CREATE     PROCEDURE dbo.GetTransactionByLocation
       	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    Location
		WHERE   LocationId= @LocationId)	

	BEGIN 

		SELECT TOP 50 (TE.FirstName)  AS TenantName, 
			T.CreatedDate, TransactionDate, TT.TransactionTypeName, 
			TM.PaymentMethodName AS TransactionMethodName, T.Comments, 
			TT.DebitCredit, T.TransactionAmount 
		FROM    [Transaction] T INNER JOIN [Tenant] TE ON T.TenantId = TE.TenantId
		INNER JOIN TransactionType TT ON T.TransactionTypeId = TT.TransactionTypeId
		INNER JOIN PaymentMethod TM ON T.TransactionMethodId = TM.PaymentMethodId
		WHERE   T.LocationId= @LocationId 
		
		ORDER BY T.TransactionId DESC

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetTransactionByTenant [SQL_STORED_PROCEDURE]






CREATE     PROCEDURE dbo.GetTransactionByTenant
       	@TenantId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM    Tenant
		WHERE   TenantId= @TenantId)	

	BEGIN 

		SELECT (TE.FirstName)  AS TenantName, 
			T.CreatedDate, TransactionDate, TT.TransactionTypeName, 
			TM.PaymentMethodName AS TransactionMethodName, T.Comments, 
			TT.DebitCredit, T.TransactionAmount 
		FROM    [Transaction] T INNER JOIN [Tenant] TE ON T.TenantId = TE.TenantId
		INNER JOIN TransactionType TT ON T.TransactionTypeId = TT.TransactionTypeId
		INNER JOIN PaymentMethod TM ON T.TransactionMethodId = TM.PaymentMethodId
		WHERE   T.TenantId= @TenantId 
		
		ORDER BY T.TransactionId DESC

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN



GO

-- dbo.GetUserData [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.GetUserData    Script Date: 5/09/2008 5:22:13 PM ******/

CREATE   PROCEDURE dbo.GetUserData
	@UserId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'



IF EXISTS ( 	SELECT 	1
		FROM	[User]
		WHERE	UserId = @UserId )	

	BEGIN 

		SELECT *
		FROM    [User]
		WHERE   UserId= @UserId 

	END

ELSE 

	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetUsers [SQL_STORED_PROCEDURE]







CREATE   PROCEDURE [dbo].[GetUsers]
	@FirstName	varchar(50),
	@LastName	varchar(50),
	@RoleId		int,
	@Status 	char(1),
	@Output	varchar(100)	OUTPUT

AS


DECLARE @Error 		int
DECLARE @SELECT		varchar(400)
DECLARE @WHERE		varchar(400)
DECLARE @ORDER		varchar(200)



SET 	@Error = 0
SET	@SELECT = 'SELECT  TOP 150 UserId, (O.FirstName + '' '' + O.LastName) as FullName, O.LoginId, R.RoleName  
	FROM    [User] O INNER JOIN Role R ON R.RoleId = O.RoleId'
SET 	@WHERE = ''
SET 	@ORDER = ' ORDER BY FullName'
SET 	@Output = 'Success'

IF @FirstName <> ''
	BEGIN
		SET @FirstName = REPLACE(@FirstName,'''','''''')
		SET @WHERE = @WHERE + ' O.FirstName LIKE ''%' + @FirstName + '%'' AND'
	END

IF @LastName <> ''
	BEGIN
		SET @LastName = REPLACE(@LastName,'''','''''')
		SET @WHERE = @WHERE + ' O.LastName LIKE ''%' + @LastName + '%'' AND'
	END

IF @RoleId <> 0
	BEGIN
		SET @WHERE = @WHERE + ' O.RoleId = ' + CONVERT(varchar,@RoleId) + ' AND'
	END

IF @Status <> ''
	BEGIN
		SET @WHERE = @WHERE + ' O.Status = ''' + @Status + ''' AND'
	END

IF @WHERE <> ''
	BEGIN
		SET @WHERE = ' WHERE' + @WHERE
		SET @WHERE = LEFT(@WHERE, LEN(@WHERE)-4)
	END


EXECUTE (
@SELECT + @WHERE + @ORDER
)

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.GetVMenuItems [SQL_STORED_PROCEDURE]










CREATE      PROCEDURE [dbo].[GetVMenuItems]
	@HMenuId	int,
	@Output	varchar(100)	OUTPUT
AS


DECLARE @Error 		int

	SELECT * FROM VMenuItems WHERE Active = 1 AND HMenuId = @HMenuId ORDER BY VMenuId

SET @Error = @@ERROR


IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END


RETURN  

ERR_EXIT:
	
	RETURN








GO

-- dbo.InsertAddressBuffer [SQL_STORED_PROCEDURE]




/****** Object:  Stored Procedure dbo.InsertAddressBuffer    Script Date: 5/09/2008 5:22:20 PM ******/




CREATE    PROCEDURE dbo.InsertAddressBuffer
	@LocationId		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error 	int
DECLARE @Address	varchar(100)
DECLARE @Suburb 	varchar(50)
DECLARE @State	varchar(20)
DECLARE @PostCode	varchar(10)
DECLARE @Country	varchar(50)

SET 	@Error = 0
SET 	@Output = 'Success'

IF EXISTS ( SELECT 1 FROM Location WHERE LocationId = @LocationId )
  BEGIN
	DECLARE AddressCursor CURSOR FOR
		SELECT Address, Suburb, State, PostCode, Country FROM Location
		WHERE LocationId = @LocationId
	OPEN AddressCursor
	FETCH NEXT FROM AddressCursor 
		INTO @Address, @Suburb, @State, @PostCode, @Country 
	IF @@FETCH_STATUS = 0
	  BEGIN
	BEGIN TRANSACTION
	  BEGIN
		INSERT		AddressBuffer(
				Address,
				Suburb,
				State,
				PostCode,
				Country)

		VALUES		(@Address,
				@Suburb,
				@State,
				@PostCode,
				@Country)
	  END

	SET @Error = @@ERROR

	IF @Error > 0 

	  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	  END

	COMMIT TRANSACTION
	  END
	CLOSE AddressCursor
	DEALLOCATE AddressCursor
	RETURN  
  END

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN






GO

-- dbo.InsertContract [SQL_STORED_PROCEDURE]





/****** Object:  Stored Procedure dbo.InsertContract    Script Date: 5/09/2008 5:22:22 PM ******/







CREATE       PROCEDURE dbo.InsertContract

	@LocationId			int,
	@TenantId			int,
	@ContractDate			datetime,
	@RentAmount			decimal(9,2),
	@NumberOfPayments		int,
	@PaymentIntervalId		int,
	@PaymentMethodId		int,
	@LeaseStartDate		datetime,
	@LeaseEndDate			datetime,
	@LeasePeriod			decimal(9,2),
	@DepositBondPeriod		decimal(9,2),
	@DepositBondAmount		decimal(9,2),
	@DepositBondDate		datetime,
	@FirstPaymentDate		datetime,
	@FirstPaymentAmount		decimal(9,2),
	@FinalPaymentDate		datetime,
	@FinalPaymentAmount		decimal(9,2),
	@GraceDays			int,
	@Createdby			int,
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error				int
DECLARE @ContractId			int
DECLARE @RenewTimes			int
DECLARE @UserName			varchar(50)
DECLARE @TenantName			varchar(50)
DECLARE @NoteText			varchar(200)

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

IF EXISTS ( 	SELECT 	1
		FROM	Contract
		WHERE	LocationId = @LocationId
		AND TenantID = @TenantId )	


  BEGIN
	UPDATE Contract
	SET		Active = 0,
			LastUpdated = GETDATE(),
			LastUpdatedBy = @CreatedBy
	WHERE	Active = 1
			AND LocationId = @LocationId
			AND TenantId = @TenantId
  END

	SET @ContractId = (
			SELECT ISNULL(max(Contractid),0)+1 AS ContractId 
			FROM Contract
		)

	INSERT	Contract(
			ContractId,
			LocationId,
			TenantId,
			ContractDate,
			RentAmount,
			NumberOfPayments,
			PaymentIntervalId,
			PaymentMethodId,
			LeaseStartDate,
			LeaseEndDate,
			LeasePeriod,
			DepositBondPeriod,
			DepositBondAmount,
			DepositBondDate,
			StatusId,
			Active,
			FirstPaymentDate,
			FirstPaymentAmount,
			FinalPaymentDate,
			FinalPaymentAmount,
			GraceDays,
			CreatedDate,
			CreatedBy,
			LastUpdated,
			LastUpdatedBy
		)
	VALUES	(
			@ContractId,
			@LocationId,
			@TenantId,
			@ContractDate,
			@RentAmount,
			@NumberOfPayments,
			@PaymentIntervalId,
			@PaymentMethodId,
			@LeaseStartDate,
			@LeaseEndDate,
			@LeasePeriod,
			@DepositBondPeriod,
			@DepositBondAmount,
			@DepositBondDate,
			1,
			1,
			@FirstPaymentDate,
			@FirstPaymentAmount,
			@FinalPaymentDate,
			@FinalPaymentAmount,
			@GraceDays,
			GETDATE(),
			@CreatedBy,
			GETDATE(),
			@CreatedBy
		)

	SET @UserName = (SELECT FirstName + '  ' + LastName FROM [User] WHERE UserId =  @CreatedBy) 
	SET @TenantName = (SELECT FirstName + '  ' + LastName FROM [Tenant] WHERE TenantId =  @TenantId) 
	SET @RenewTimes = (SELECT RenewTimes FROM [Tenant] WHERE TenantId =  @TenantId) + 1
	
-- Update Location for leasing info
	UPDATE	Location
	SET		TenantId = @TenantId,
			StatusId = 2,		-- 2 - Leased
			ContractId = @ContractId,
			LeaseStartDate = @LeaseStartDate,
			LeaseEndDate = @LeaseEndDate,
			Charges = @DepositBondAmount,
			NextAction = 'Deposit Bond',
			NextActionDate = @DepositBondDate,
			LastUpdated = GETDATE(),
			LastUpdatedBy = @CreatedBy
	WHERE	LocationId = @LocationId

-- Update Tenant for leasing info
	UPDATE	Tenant
	SET		ContractId = @ContractId,
			LocationId = @LocationId,
			ContractDate = @DepositBondDate,
			LeaseStartDate = @LeaseStartDate,
			LeaseEndDate = @LeaseEndDate,
			LeasePeriod = @LeasePeriod,
			RenewTimes = @RenewTimes,
			LastUpdated = GETDATE(),
			LastUpdatedBy = @CreatedBy
	WHERE	TenantId = @TenantId


--- Add Note
	SET	@NoteText = 'Contract #' + CONVERT(varchar, @ContractId) + ' is added by ' 
			+ @UserName + '. It is Leased to ' + @TenantName + '.'
	EXEC InsertNote @LocationId, @TenantId, @ContractId, @NoteText, @CreatedBy, @Output

--- give back the new ContractId
	SELECT @ContractId AS ContractId


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN








GO

-- dbo.InsertFile [SQL_STORED_PROCEDURE]










CREATE        PROCEDURE dbo.InsertFile
	@LocationId		int,
	@TenantId		int,
	@FileName		VARCHAR(100),
	@Page			VARCHAR(1),
	@UploadedBy		int,
	@Output		varchar(100)	OUTPUT
AS

DECLARE @Error int
DECLARE @UserName 	varchar(100)
DEcLARE @NoteText 	varchar(200)

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
  BEGIN

		INSERT		[File] (
				LocationId,
				TenantId,
				FilePath,
				[FileName],
				DateUploaded,
				UploadedBy)

		VALUES		(@LocationId,
				@TenantId,
				LTRIM(STR(@LocationId)) + '/' + @Page + '/' + @FileName,
				@FileName,
				GETDATE(),
				@UploadedBy)

		SET @UserName = (SELECT FirstName + '  ' + LastName FROM [User] WHERE UserId =  @UploadedBy) 

		SET @NoteText = 'New file uploaded by ' + @UserName

		EXEC InsertNote @LocationId, @TenantId, 0, @NoteText, @UploadedBy, @Output

  END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN








GO

-- dbo.InsertManifest [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.InsertManifest    Script Date: 5/09/2008 5:22:20 PM ******/




CREATE   PROCEDURE dbo.InsertManifest
	@ManifestCategoryId		int,
	@VersionId			int,
	@Content			VARCHAR(1000),
	@CreatedBy			int,
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
IF (LTRIM(RTRIM(@Content)) <> '') 
  BEGIN
	INSERT		Manifest(
				ManifestCategoryId,
				VersionId,
				Content,
				CreatedDate,
				CreatedBy)

	VALUES		(@ManifestCategoryId,
				@VersionId,
				@Content,
				GETDATE(),
				@CreatedBy)


  END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN





GO

-- dbo.InsertManifestCategory [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.InsertManifestCategory    Script Date: 5/09/2008 5:22:18 PM ******/




CREATE            PROCEDURE dbo.InsertManifestCategory
	@ManifestCategory			varchar(30),
	@CreatedBy			int,
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error		int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

IF NOT EXISTS ( 	SELECT 	1
		FROM	ManifestCategory
		WHERE	ManifestCategory = @ManifestCategory)


	BEGIN
		INSERT INTO ManifestCategory
				([ManifestCategory], 
				[CreatedDate], 
				[CreatedBy])
			VALUES (@ManifestCategory,
				GETDATE(),
				@CreatedBy)
	END
ELSE
	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN





GO

-- dbo.InsertManifestVersion [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.InsertManifestVersion    Script Date: 5/09/2008 5:22:18 PM ******/




CREATE           PROCEDURE dbo.InsertManifestVersion
	@VersionName			varchar(1000),
	@CreatedBy			int,
	@Release			bit,
	@Output			varchar(100)	OUTPUT
	
AS

DECLARE @Error		int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

IF NOT EXISTS ( 	SELECT 	1
		FROM	ManifestVersion
		WHERE	VersionName = @VersionName)


	BEGIN
		INSERT INTO ManifestVersion
				([VersionName], 
				[Release],
				[CreatedDate], 
				[CreatedBy])
			VALUES (@VersionName,
				@Release,
				GETDATE(),
				@CreatedBy)
	END
ELSE
	BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	END


SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN




GO

-- dbo.InsertNote [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.InsertNote    Script Date: 5/09/2008 5:22:14 PM ******/


CREATE  PROCEDURE dbo.InsertNote

	@LocationId		int,
	@TenantId		int,
	@ContractId		int,
	@NoteText		VARCHAR(1000),
	@CreatedBy		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

	BEGIN
		INSERT		Note(
				LocationId,
				TenantId,
				ContractId,
				NoteText,
				CreatedDate,
				CreatedBy)

		VALUES		(@LocationId,
				@TenantId,
				@ContractId,
				@NoteText,
				GETDATE(),
				@CreatedBy)


END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN




GO

-- dbo.InsertRentPayment [SQL_STORED_PROCEDURE]






CREATE     PROCEDURE dbo.InsertRentPayment

	@ContractId		int,
	@LocationId		int,
	@TenantId		int,
	@Description		varchar(50),
	@Amount		decimal(9,2),
	@PaymentOrder		int,
	@DueDate		datetime,
	@UserId			int,
	@Output		VARCHAR(100)	OUTPUT
	
AS

DECLARE @Error 		int
DECLARE @ArrangementId 	int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

  BEGIN
	INSERT	RentPayment (
			ContractId,
			LocationId,
			TenantId,
			PaymentOrder,
			Type,
			[Description],
			Amount,
			DueDate,
			CreatedBy
			
		)

	VALUES	(	@ContractId,
			@LocationId,
			@TenantId,
			@PaymentOrder,
			LEFT(@Description,1),
			@Description,
			@Amount,
			@DueDate,
			@UserId
		)
  END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

SELECT MAX(RentpaymentId) AS RentPaymentId FROM RentPayment

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN






GO

-- dbo.InsertRentReceiptBuffer [SQL_STORED_PROCEDURE]










CREATE         PROCEDURE dbo.InsertRentReceiptBuffer
	@RentPaymentId	int,
	@UserId			int,
	@InsertNote		bit,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error 		int
DECLARE @LocationId		int
DECLARE @TenantId		int
DECLARE @ContractId		int
DECLARE @ReceiptId		varchar(10)
DECLARE @NoteText		varchar(200)

SET 	@Error = 0
SET 	@Output = 'Success'
SET	@LocationId = (SELECT LocationId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
SET	@TenantId = (SELECT LocationId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
SET	@ContractId = (SELECT LocationId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
SET 	@ReceiptId = (SELECT CONVERT(varchar, ContractId) + '-' +
		 CONVERT(varchar, PaymentOrder) FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
SET	@NoteText = (SELECT Description FROM RentPayment  WHERE RentPaymentId = @RentPaymentId)
SET	@NoteText = 'Print the rent receipt (ID: ' + @ReceiptId + ') for ' + @NoteText

INSERT INTO RentReceiptBuffer ( RentPaymentId )
VALUES ( @RentPaymentId )

IF (@InsertNote = 1)
	EXECUTE InsertNote @LocationId, @TenantId, @ContractId, @NoteText, @UserId, @Output

SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN





GO

-- dbo.InsertTransaction [SQL_STORED_PROCEDURE]


/****** Object:  Stored Procedure dbo.InsertTransaction    Script Date: 5/09/2008 5:22:24 PM ******/









CREATE      PROCEDURE dbo.InsertTransaction

	@TransactionDate	datetime,
	@TransactionTypeId	int,
	@TransactionAmount	decimal(9,2),
	@TransactionMethodId	int,
	@LocationId		int,
	@TenantId		int,
	@ContractId		int,
	@BSB			varchar(10),
	@AccountNumber	varchar(20),
	@BankName		varchar(30),
	@ChequeNumber		varchar(20),
	@Hold			bit,
	@ReceiptNumber		varchar(20),
	@Comments		varchar(200),
	@Processed		int,
	@CreatedBy		int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error 				int
DECLARE @TransactionTypeName			varchar(50)
DECLARE @TransactionMethodName			varchar(20)
DECLARE @UserName				varchar(40)
DECLARE @NoteText				varchar(500)

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION

-- Insert transaction
	
  BEGIN
	SET @TransactionTypeName = ( SELECT TransactionTypeName FROM TransactionType WHERE
					TransactionTypeId = @TransactionTypeId )
	SET @TransactionMethodName = ( SELECT PaymentMethodName FROM PaymentMethod WHERE
					PaymentMethodId = @TransactionMethodId )
	SET @UserName = ( SELECT FirstName + ' ' + LastName FROM [User] WHERE
					UserId = @CreatedBy )

	INSERT	[Transaction](
			TransactionDate,
			LocationId,
			TenantId,
			ContractId,
			TransactionTypeId,
			TransactionAmount,
			TransactionMethodId,
			BSB,
			AccountNumber,
			BankName,
			ChequeNumber,
			Hold,
			ReceiptNumber,
			Comments,
			Processed,
			CreatedBy)

	VALUES	(@TransactionDate,
			@LocationId,
			@TenantId,
			@ContractId,
			@TransactionTypeId,
			@TransactionAmount,
			@TransactionMethodId,
			@BSB,
			@AccountNumber,
			@BankName,
			@ChequeNumber,
			@Hold,
			@ReceiptNumber,
			@Comments,
			@Processed,
			@CreatedBy)
  END



SET @Error = @@ERROR
IF @Error > 0 
  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END

-- Insert note

IF @TransactionTypeId = 1
  BEGIN
	IF @TransactionMethodId = 3
	  BEGIN
		SET @NoteText = 'New transaction: type ' + @TransactionTypeName + ', cheque number ' +  ISNULL(@ChequeNumber, '  ') + ' from bank ' +  ISNULL(@BankName, '  ') + ', amount $' + cast(@TransactionAmount as varchar(10)) + '.'
	  END
	ELSE
	  BEGIN
		SET @NoteText = 'New transaction: type ' + @TransactionTypeName + ', method ' +  @TransactionMethodName + ', receipt # ' +  ISNULL(@ReceiptNumber, '  ') + ', amount $' + cast(@TransactionAmount as varchar(10)) + '.'
	  END
  END
ELSE
  BEGIN
	SET @NoteText = 'New transaction: type ' + @TransactionTypeName + ', amount $' + cast(@TransactionAmount as varchar(10)) + '.'
  END

EXECUTE InsertNote @LocationId, @TenantId, @ContractId, @NoteText, @CreatedBy, '  '


SET @Error = @@ERROR
IF @Error > 0 
  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END

				
COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN
GO

-- dbo.InsertUpdateLocation [SQL_STORED_PROCEDURE]











/****** Object:  Stored Procedure dbo.InsertUpdateLocation    Script Date: 5/09/2008 5:22:22 PM ******/







CREATE               PROCEDURE dbo.InsertUpdateLocation

	@LocationId		int,
	@OpRoleId		int,
	@RoomNum		VARCHAR(5),
	@Address		VARCHAR(100),
	@Suburb		VARCHAR(50),
	@State			VARCHAR(20),
	@PostCode		VARCHAR(10),
	@Country		VARCHAR(50),
	@StatusId		int,
	@CreatedBy		int,
	@LastUpdatedBy	int,
	@Output		VARCHAR(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
IF @OpRoleId <> 1		-- Restricted User: cannot modify / update
  BEGIN
	IF EXISTS (
	 	SELECT 	1
		FROM	[Location]
		WHERE	LocationId = @LocationId 
	) 

	  BEGIN
		UPDATE	[Location]
		SET		RoomNum = @RoomNum,
				Address = @Address,
				Suburb = @Suburb,
				State = @State,
				PostCode = @PostCode,
				Country = @Country,
				StatusId = @StatusId,
				LastUpdated = GETDATE(),
				LastUpdatedBy = @LastUpdatedBy
		WHERE	LocationId = @LocationId

		EXECUTE InsertNote @LocationId, 0, 0, 'Location content is modified', @LastUpdatedBy, '  ' 

	  END
	ELSE
	  BEGIN
		SET @LocationId = (SELECT ISNULL(MAX(LocationId),0) FROM [Location]) + 1
		INSERT	[Location]
		(
				LocationId,
				RoomNum,
				Address,
				Suburb,
				State,
				PostCode,
				Country,
				StatusId,
				CreatedDate,
				CreatedBy,
				LastUpdated,
				LastUpdatedBy
		)
		VALUES	(
				@LocationId,
				@RoomNum,
				@Address,
				@Suburb,
				@State,
				@PostCode,
				@Country,
				@StatusId,
				GETDATE(),
				@CreatedBy,
				'1901-01-01',
				@LastUpdatedBy
		)
	  END
END
SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN






GO

-- dbo.InsertUpdateTenant [SQL_STORED_PROCEDURE]








CREATE                  PROCEDURE dbo.InsertUpdateTenant

	@TenantId		int,
	@OpRoleId		int,
	@FirstName		VARCHAR(50),
	@LastName		VARCHAR(50),
	@DateOfBirth		VARCHAR(10),
	@DriverLicence		VARCHAR(20),
	@Status		CHAR(1),
	@WorkPhone		VARCHAR(20),
	@MobilePhone		VARCHAR(20),
	@BSB			VARCHAR(10),
	@AccountNumber	VARCHAR(20),
	@PaymentMethodId	int,
	@CreatedBy		int,
	@LastUpdatedBy	int,
	@Output		VARCHAR(100)	OUTPUT
	
AS

DECLARE @Error int
SET DATEFORMAT dmy

SET 	@Error = 0
SET 	@Output = 'Success'


BEGIN TRANSACTION
IF (@OpRoleId <> 1) 		-- Restricted User & TenantId = 0 : cannot modify / update
  BEGIN
	IF EXISTS (
	 	SELECT 	1
		FROM	[Tenant]
		WHERE	(TenantId = @TenantId) AND (@TenantId <> 0) 
	) 

	  BEGIN
		UPDATE	[Tenant]
		SET		FirstName = @FirstName,
				LastName = @LastName,
				DateOfBirth = @DateOfBirth,
				DriverLicence = @DriverLicence,
				Status = @Status,
				MobilePhone = @MobilePhone,
				WorkPhone = @WorkPhone,
				BSB = @BSB,
				AccountNumber = @AccountNumber,
				PaymentMethodId = @PaymentMethodId,
				LastUpdated = GETDATE(),
				LastUpdatedBy = @LastUpdatedBy
		WHERE	TenantId = @TenantId

		EXECUTE InsertNote 0, @TenantId, 0, 'Tenant content is modified', @LastUpdatedBy, '  ' 

	  END
	ELSE
	  BEGIN
		SET @TenantId = (SELECT MAX(TenantId) FROM [Tenant]) + 1
		INSERT	[Tenant]
		(
				TenantId,
				FirstName,
				LastName,
				DateOfBirth,
				Status,
				DriverLicence,
				MobilePhone,
				WorkPhone,
				BSB,
				AccountNumber,
				PaymentMethodId,
				CreatedDate,
				CreatedBy,
				LastUpdated,
				LastUpdatedBy
		)
		VALUES	(
				@TenantId,
				@FirstName,
				@LastName,
				@DateOfBirth,
				@Status,
				@DriverLicence,
				@MobilePhone,
				@WorkPhone,
				@BSB,
				@AccountNumber,
				@PaymentMethodId,
				GETDATE(),
				@CreatedBy,
				'01/01/1901',
				@LastUpdatedBy
		)
	  END
END
SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN









GO

-- dbo.InsertUpdateUser [SQL_STORED_PROCEDURE]







/****** Object:  Stored Procedure dbo.InsertUpdateUser    Script Date: 5/09/2008 5:22:22 PM ******/







CREATE           PROCEDURE dbo.InsertUpdateUser

	@UserId		int,
	@OpRoleId		int,
	@FirstName		VARCHAR(50),
	@LastName		VARCHAR(50),
	@LoginId		VARCHAR(10),
	@RoleId			int,
	@Status		CHAR(1),
	@PhoneNumber		VARCHAR(20),
	@CreatedBy		int,
	@LastUpdatedBy	int,
	@Output		VARCHAR(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
IF @OpRoleId <> 1		-- Restricted User: cannot modify / update
  BEGIN
	IF EXISTS (
	 	SELECT 	1
		FROM	[User]
		WHERE	UserId = @UserId 
	) 

	  BEGIN
		UPDATE	[User]
		SET		FirstName = @FirstName,
				LastName = @LastName,
				LoginId = @LoginId,
				RoleId = @RoleId,
				Status = @Status,
				PhoneNumber = @PhoneNumber,
				LastUpdated = GETDATE(),
				LastUpdatedBy = @LastUpdatedBy
		WHERE	UserId = @UserId

	  END
	ELSE
	  BEGIN
		SET @UserId = (SELECT MAX(UserId) FROM [User]) + 1
		INSERT	[User]
		(
				UserId,
				FirstName,
				LastName,
				LoginId,
				Pwd,
				Salt,
				RoleId,
				Status,
				PhoneNumber,
				LastLogin,
				CreatedDate,
				CreatedBy,
				LastUpdated,
				LastUpdatedBy
		)
		VALUES	(
				@UserId,
				@FirstName,
				@LastName,
				@LoginId,
				'3D19CC2979D1A577F9638FAF43EFC639F3E45AAA',
				'    ',
				@RoleId,
				@Status,
				@PhoneNumber,
				'01/01/1901',
				GETDATE(),
				@CreatedBy,
				'01/01/1901',
				@LastUpdatedBy
		)
	  END
END
SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN


GO

-- dbo.Login [SQL_STORED_PROCEDURE]





CREATE              PROCEDURE [dbo].[Login]
	@LoginId			varchar(10),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

SET DATEFORMAT dmy
  BEGIN 
	SELECT * FROM [User]
	WHERE LoginId = @LoginId
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN
GO

-- dbo.ManifestVersionRelease [SQL_STORED_PROCEDURE]







/****** Object:  Stored Procedure dbo.InsertUpdateLocation    Script Date: 5/09/2008 5:22:22 PM ******/







CREATE           PROCEDURE dbo.ManifestVersionRelease

	@VersionId		int,
	@CreatedBy		int,
	@Output		VARCHAR(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
IF EXISTS (
 	SELECT 	1
	FROM	[ManifestVersion]
	WHERE	VersionId = @VersionId 
) 
  BEGIN
	UPDATE	[ManifestVersion]
	SET		Release = 1,
			CreatedDate = GETDATE(),
			CreatedBy = @CreatedBy
	WHERE	VersionId = @VersionId
  END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN


GO

-- dbo.PostDepositToTransaction [SQL_STORED_PROCEDURE]










CREATE        PROCEDURE dbo.PostDepositToTransaction
	@TransactionDate	datetime,
	@RentPaymentId	int,
	@ContractId		int,
	@LocationId		int,
	@TenantId		int,
	@PaymentOrder		int,
	@Amount		decimal(9,2),
	@Comments		varchar(50),
	@UserId			int,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error 		int
DECLARE @TransactionMethodId	int
DECLARE @BSB 			varchar(10)
DECLARE @AccountNumber 	varchar(20)
DECLARE @ReceiptNumber 	varchar(20)

SET 	@Error = 0
SET 	@Output = 'Success'
SET	@TransactionMethodId = (SELECT PaymentMethodId FROM Tenant WHERE TenantId = @TenantId)
SET	@BSB = (SELECT BSB FROM Tenant WHERE TenantId = @TenantId)
SET	@AccountNumber = (SELECT AccountNumber FROM Tenant WHERE TenantId = @TenantId)
SET	@ReceiptNumber = CONVERT(varchar, @ContractId) + '-' + CONVERT(varchar, @PaymentOrder)

-- insert transaction for deposit (payment)
EXEC InsertTransaction @TransactionDate, 1, @Amount, @TransactionMethodId, 
	@LocationId, @TenantId, @ContractId, @BSB, @AccountNumber, '', '',
	0, @ReceiptNumber, @Comments, 1, @UserId, '  '

-- update rent payment table
UPDATE RentPayment SET PaidDate = @TransactionDate,
	PaidAmount = @Amount
WHERE RentPaymentId = @RentPaymentId


SET @Error = @@ERROR

IF @Error > 0 

  BEGIN
	SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
	GOTO ERR_EXIT
  END


RETURN  

ERR_EXIT:
	
	RETURN




GO

-- dbo.PostRentPaymentToTransaction [SQL_STORED_PROCEDURE]












CREATE          PROCEDURE dbo.PostRentPaymentToTransaction
	@TransactionDate	datetime,
	@UserId			int,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error 		int
DECLARE @TransactionMethodId	int
DECLARE @BSB 			varchar(10)
DECLARE @AccountNumber 	varchar(20)
DECLARE @ReceiptNumber 	varchar(20)
DECLARE @ContractId		int
DECLARE @LocationId		int
DECLARE @TenantId		int
DECLARE @PaymentOrder	int
DECLARE @Comments		varchar(50)
DECLARE @NextCharges		int
DECLARE @NextActionDate	datetime
DECLARE @RentPaymentId	int
DECLARE @Amount		decimal(9,2)

SET 	@Error = 0
SET 	@Output = 'Success'

DECLARE RentPaymentCursor CURSOR FOR
	SELECT B.RentPaymentId, R.Amount FROM RentReceiptBuffer B INNER JOIN RentPayment R
	ON B.RentPaymentId = R.RentPaymentId ORDER BY B.RentPaymentId

OPEN RentPaymentCursor
FETCH NEXT FROM RentPaymentCursor
	INTO @RentPaymentId, @Amount
WHILE @@FETCH_STATUS = 0 
  BEGIN

	SET	@ContractId = (SELECT ContractId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@LocationId = (SELECT LocationId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@TenantId = (SELECT TenantId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@PaymentOrder = (SELECT PaymentOrder FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@ReceiptNumber = CONVERT(varchar, @ContractId) + '-' + CONVERT(varchar, @PaymentOrder)
	SET	@Comments = (SELECT [Description] FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@TransactionMethodId = (SELECT PaymentMethodId FROM Tenant WHERE TenantId = @TenantId)
	SET	@BSB = (SELECT BSB FROM Tenant WHERE TenantId = @TenantId)
	SET	@AccountNumber = (SELECT AccountNumber FROM Tenant WHERE TenantId = @TenantId)
	
	
	-- insert transaction for deposit (payment)
	EXEC InsertTransaction @TransactionDate, 1, @Amount, @TransactionMethodId, 
		@LocationId, @TenantId, @ContractId, @BSB, @AccountNumber, '', '',
		0, @ReceiptNumber, @Comments, 1, @UserId, '  '
	
	-- update location record
	IF (@PaymentOrder = (SELECT COUNT(RentPaymentId) FROM RentPayment WHERE ContractId = @ContractId))
	  BEGIN
		SET	@NextCharges = (SELECT DepositBondAmount FROM Contract WHERE ContractId = @ContractId)
		SET	@NextActionDate = (SELECT LeaseEndDate FROM Contract WHERE ContractId = @ContractId)
		SET	@Comments = 'Deposit Return'
	  END
	ELSE
	  BEGIN	
		SET	@NextCharges = (SELECT Amount FROM RentPayment WHERE RentPaymentId = @RentPaymentId+1)
		SET	@NextActionDate = (SELECT DueDate FROM RentPayment WHERE RentPaymentId = @RentPaymentId+1)
		SET	@Comments = 'Rent Payment'
	  END
	UPDATE Location SET Charges = @NextCharges,
		NextAction = @Comments,
		NextActionDate = @NextActionDate,
		LastUpdated = GETDATE(),
		LastUpdatedBy = @UserId
	WHERE LocationId = @LocationId
	
	-- update rent payment record
	UPDATE RentPayment SET PaidAmount = @Amount,
		PaidDate = @TransactionDate,
		LastUpdated = GETDATE(),
		LastUpdatedBy = @UserId
	WHERE RentPaymentId = @RentPaymentId
	
	SET @Error = @@ERROR
	
	IF @Error > 0 
	
	  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	  END

	FETCH NEXT FROM RentPaymentCursor
		INTO @RentPaymentId, @Amount

  END

CLOSE RentPaymentCursor
DEALLOCATE RentPaymentCursor

RETURN  

ERR_EXIT:
	
	RETURN






GO

-- dbo.ProcessPostRentPaymentToTransaction [SQL_STORED_PROCEDURE]











CREATE         PROCEDURE dbo.ProcessPostRentPaymentToTransaction
	@RentCollectionDate	datetime,
	@ContractId		int,
	@UserId			int,
	@Output		varchar(100)	OUTPUT

AS

DECLARE @Error 		int
DECLARE @TransactionMethodId	int
DECLARE @BSB 			varchar(10)
DECLARE @AccountNumber 	varchar(20)
DECLARE @ReceiptNumber 	varchar(20)
DECLARE @LocationId		int
DECLARE @TenantId		int
DECLARE @PaymentOrder	int
DECLARE @Comments		varchar(50)
DECLARE @NextCharges		int
DECLARE @NextActionDate	datetime
DECLARE @RentPaymentId	int
DECLARE @Amount		decimal(9,2)
DECLARE @DueDate		datetime

SET 	@Error = 0
SET 	@Output = 'Success'
SET 	DATEFORMAT dmy

DECLARE RentPaymentCursor CURSOR FOR
	SELECT R.RentPaymentId, R.Amount FROM RentPayment R
	WHERE R.DueDate <= @RentCollectionDate
	ORDER BY R.RentPaymentId

OPEN RentPaymentCursor
FETCH NEXT FROM RentPaymentCursor
	INTO @RentPaymentId, @Amount
WHILE @@FETCH_STATUS = 0 
  BEGIN

	SET	@ContractId = (SELECT ContractId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@LocationId = (SELECT LocationId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@TenantId = (SELECT TenantId FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@PaymentOrder = (SELECT PaymentOrder FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@ReceiptNumber = CONVERT(varchar, @ContractId) + '-' + CONVERT(varchar, @PaymentOrder)
	SET	@Comments = (SELECT [Description] FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	SET	@TransactionMethodId = (SELECT PaymentMethodId FROM Tenant WHERE TenantId = @TenantId)
	SET	@BSB = (SELECT BSB FROM Tenant WHERE TenantId = @TenantId)
	SET	@AccountNumber = (SELECT AccountNumber FROM Tenant WHERE TenantId = @TenantId)
	SET	@DueDate = (SELECT DueDate FROM RentPayment WHERE RentPaymentId = @RentPaymentId)
	
	
	-- insert transaction for deposit (payment)
	EXEC InsertTransaction @DueDate, 1, @Amount, @TransactionMethodId, 
		@LocationId, @TenantId, @ContractId, @BSB, @AccountNumber, '', '',
		0, @ReceiptNumber, @Comments, 1, @UserId, '  '
	
	-- update location record
	SET	@NextCharges = (SELECT Amount FROM RentPayment WHERE RentPaymentId = @RentPaymentId+1)
	SET	@NextActionDate = (SELECT DueDate FROM RentPayment WHERE RentPaymentId = @RentPaymentId+1)
	
	UPDATE Location SET Charges = @NextCharges,
		NextAction = 'Rent Payment',
		NextActionDate = @NextActionDate,
		LastUpdated = GETDATE(),
		LastUpdatedBy = @UserId
	WHERE LocationId = @LocationId
	
	-- update rent payment record
	UPDATE RentPayment SET PaidAmount = @Amount,
		PaidDate = @DueDate,
		LastUpdated = GETDATE(),
		LastUpdatedBy = @UserId
	WHERE RentPaymentId = @RentPaymentId
	
	SET @Error = @@ERROR
	
	IF @Error > 0 
	
	  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	  END

	FETCH NEXT FROM RentPaymentCursor
		INTO @RentPaymentId, @Amount

  END

CLOSE RentPaymentCursor
DEALLOCATE RentPaymentCursor

RETURN  

ERR_EXIT:
	
	RETURN





GO

-- dbo.ResetPassword [SQL_STORED_PROCEDURE]



/****** Object:  Stored Procedure dbo.dsResetPassword    Script Date: 5/09/2008 5:22:23 PM ******/
CREATE    PROCEDURE dbo.ResetPassword

	@UserId		int,
	@OpRoleId		int,
	@LastUpdatedBy	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @Error int

SET 	@Error = 0
SET 	@Output = 'Success'

BEGIN TRANSACTION
IF @OpRoleId <> 1		-- Restricted User: cannot reset
  BEGIN
	IF EXISTS ( 	SELECT 	1
		FROM	[User]
		WHERE	UserId = @UserId 
	)	

	  BEGIN
		UPDATE		[User]

		SET		Pwd = '3D19CC2979D1A577F9638FAF43EFC639F3E45AAA',
				Salt = '    ',
				Status = 1,
				LastUpdated = GETDATE(),
				LastUpdatedBy = @LastUpdatedBy
			
		WHERE		UserId = @UserId

	  END
	ELSE
	  BEGIN
		SET @Output = 'No record found'
		GOTO ERR_EXIT
	  END
  END

SET @Error = @@ERROR

IF @Error > 0 

	BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
	END

COMMIT TRANSACTION

RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION
	RETURN
GO

-- dbo.SetContractVoidComplete [SQL_STORED_PROCEDURE]







CREATE              PROCEDURE [dbo].[SetContractVoidComplete]
	@ContractId		int,
	@VoidComplete		char(1),
	@LastUpdatedBy	int,
	@Output		varchar(100)	OUTPUT
-- @VoidComplete = 'V':void, @VoidComplete = 'C':Complete	
AS


DECLARE @ERROR		int
DECLARE @TenantId		int
DECLARE @LocationId		int
DECLARE @LeaseStartDate 	varchar(10)
DECLARE @LeaseEndDate 	varchar(10)
DECLARE @DepositBondAmount	decimal(9,2)
DECLARE @Comments		varchar(70)
DECLARE @NoteText		varchar(30)
DECLARE @Today		datetime

SET DATEFORMAT dmy

BEGIN TRANSACTION
  BEGIN 
	SET @TenantId = ( SELECT TenantId FROM Contract WHERE ContractId = @ContractId )
	SET @LocationId = ( SELECT LocationId FROM Contract WHERE ContractId = @ContractId )
	SET @LeaseStartDate = ( SELECT CONVERT(varchar, LeaseStartDate, 103) FROM Contract WHERE ContractId = @ContractId )
	SET @LeaseEndDate = ( SELECT CONVERT(varchar, LeaseEndDate, 103) FROM Contract WHERE ContractId = @ContractId )
	SET @DepositBondAmount = ( SELECT DepositBondAmount FROM Contract WHERE ContractId = @ContractId )
	SET @Comments = 'Deposit Refund - Contract #' + CONVERT(varchar, @ContractId) + ' : ' + @LeaseStartdate + ' - ' + @LeaseEndDate
	SET @Today = GETDATE()

-- Reset all fields in Location table
	UPDATE [Location] 
		SET StatusId = 1,		-- Vacant from Leased
		TenantId = 0,			-- marked NO ONE
		ContractId = 0,
		LeaseStartDate = '1/1/1901',
		LeaseEndDate = '1/1/1901',
		Charges = 0,
		NextAction = '',
		NextActionDate = '1/1/1901',
		LastUpdatedBy = @LastUpdatedBy,
		LastUpdated = GETDATE()
		WHERE LocationId = @LocationId

-- Reset all fields in Tenant table
	UPDATE [Tenant]
		SET LocationId = 0,
		ContractId = 0,
		ContractDate = '1/1/1901',
		LeaseStartDate = '1/1/1901',
		LeaseEndDate = '1/1/1901',
		LeasePeriod = 0,
		LastUpdatedBy = @LastUpdatedBy,
		LastUpdated = GETDATE()
		WHERE TenantId = @TenantId

-- Reset all fields in Contract table, by void or complete directive
	IF @VoidComplete = 'C'
	  BEGIN
		UPDATE [Contract]
		SET Active = 0,
		StatusId = 2,				-- complete
		LastUpdatedBy = @LastUpdatedBy,
		LastUpdated = GETDATE()
		WHERE ContractId = @ContractId

		SET @NoteText = 'Contract #' + CONVERT(varchar, @ContractId) + ' is completed.'

		-- deposit bond refund (txn type: payment reversal, by cash)
		IF @VoidComplete = 'C'
			EXEC InsertTransaction @Today, 2, @DepositBondAmount, 1, 
			@LocationId, @TenantId, @ContractId, '', '', '', '', 0, '', @Comments, 1, @LastUpdatedBy, '  '
	  END
	ELSE
	  BEGIN
		UPDATE [Contract]
		SET Active = 0,
		StatusId = 3,				-- void
		LastUpdatedBy = @LastUpdatedBy,
		LastUpdated = GETDATE()
		WHERE ContractId = @ContractId

		SET @NoteText = 'Contract #' + CONVERT(varchar, @ContractId) + ' is voided.'
	  END


	EXEC InsertNote @LocationId, @TenantId, @ContractId, @NoteText, @LastUpdatedBy, '  '


  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END

COMMIT TRANSACTION
RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION	
	RETURN


GO

-- dbo.SetUserInactive [SQL_STORED_PROCEDURE]






CREATE               PROCEDURE [dbo].[SetUserInactive]
	@LoginId			varchar(10),
	@LastUpdatedBy	int,
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

SET DATEFORMAT dmy
BEGIN TRANSACTION
  BEGIN 
	IF ( LTRIM(RTRIM(@LoginId)) <> '' )
		UPDATE [User] 
		SET Status = 0,
		LastUpdatedBy = 1,
		LastUpdated = GETDATE()
		WHERE LoginId = @LoginId
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END

COMMIT TRANSACTION
RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION	
	RETURN

GO

-- dbo.UpdateLastLogin [SQL_STORED_PROCEDURE]






CREATE               PROCEDURE [dbo].[UpdateLastLogin]
	@LoginId			varchar(10),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

SET DATEFORMAT dmy
BEGIN TRANSACTION
  BEGIN 
	IF ( LTRIM(RTRIM(@LoginId)) <> '' )
		UPDATE [User] 
		SET LastLogin = GETDATE()
		WHERE LoginId = @LoginId
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END

COMMIT TRANSACTION
RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION	
	RETURN

GO

-- dbo.UpdatePassword [SQL_STORED_PROCEDURE]







CREATE                PROCEDURE [dbo].[UpdatePassword]
	@LoginId			varchar(10),
	@Pwd			varchar(50),
	@Salt			varchar(4),
	@Output		varchar(100)	OUTPUT
	
AS

DECLARE @ERROR	int

SET DATEFORMAT dmy
BEGIN TRANSACTION
  BEGIN 
	IF ( LTRIM(RTRIM(@Pwd)) <> '' ) AND ( LTRIM(RTRIM(@Salt)) <> '' ) AND ( LTRIM(RTRIM(@LoginId)) <> '' )
		UPDATE [User] 
		SET Pwd = @Pwd,
		Salt = @Salt,
		LastUpdated = GETDATE()
		WHERE LoginId = @LoginId
  END


SET @Error = @@ERROR

IF @Error > 0 
  BEGIN
		SET @Output = 'SQL error ' + STR(@Error) + ' : Transaction rolled back'
		GOTO ERR_EXIT
  END

COMMIT TRANSACTION
RETURN  

ERR_EXIT:
	ROLLBACK TRANSACTION	
	RETURN

GO

