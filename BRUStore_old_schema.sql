USE [BRUStore]
GO
/****** Object:  UserDefinedFunction [dbo].[fnSplit]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE FUNCTION [dbo].[fnSplit](
    @sInputList VARCHAR(8000) -- List of delimited items
  , @sDelimiter VARCHAR(8000) = ',' -- delimiter that separates items
) RETURNS @List TABLE (value VARCHAR(8000))

BEGIN
DECLARE @sItem VARCHAR(8000)
WHILE CHARINDEX(@sDelimiter,@sInputList,0) <> 0
 BEGIN
 SELECT
  @sItem=RTRIM(LTRIM(SUBSTRING(@sInputList,1,CHARINDEX(@sDelimiter,@sInputList,0)-1))),
  @sInputList=RTRIM(LTRIM(SUBSTRING(@sInputList,CHARINDEX(@sDelimiter,@sInputList,0)+LEN(@sDelimiter),LEN(@sInputList))))
 
 IF LEN(@sItem) > 0
  INSERT INTO @List SELECT @sItem
 END

IF LEN(@sInputList) > 0
 INSERT INTO @List SELECT @sInputList -- Put the last item in
RETURN
END
GO
/****** Object:  UserDefinedFunction [dbo].[IsValid]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE FUNCTION [dbo].[IsValid] (@MovementMasterID INT, @FKDeviceID INT )  
RETURNS bit  
BEGIN  
DECLARE @result bit =  0 

declare @TransType int,@StatusID int
select @TransType =a.FKMovementTypeID  from BRU_DeviceMovementMaster a where MovementMasterID = @MovementMasterID 
select @StatusID= a.FKStatusID from BRU_Devices a where DeviceID =  @FKDeviceID

If (@TransType =1 and @StatusID<>2) or (@TransType =2 and @StatusID<>1) or (@TransType =3 and @StatusID<>3) or (@TransType =4 and @StatusID<>4 )  or (@TransType =5 and @StatusID<>5 )
set @result= 1
else
set @result=0
RETURN (@result)

--1	Issue
--2	Receive To Store
--3	Despose
--4 Scrap

--1	In store
--2	Issued
--3	Desposed
--4 Scraped
END




GO
/****** Object:  Table [dbo].[Barcode]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Barcode](
	[ManName] [nchar](100) NULL,
	[TypeName] [nchar](100) NULL,
	[Model] [nchar](500) NULL,
	[SerialNumber] [nvarchar](500) NULL,
	[Tag] [nvarchar](300) NULL,
	[MAC] [nvarchar](300) NULL,
	[OfficeNo] [nchar](10) NULL,
	[FloorNo] [nchar](10) NULL,
	[Building] [nchar](100) NULL,
	[JobNo] [nchar](10) NULL,
	[Dept] [nchar](100) NULL,
	[Sec] [nchar](10) NULL,
	[Memory] [nchar](10) NULL,
	[PCName] [nchar](100) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Inventory2024(StoreDevices)]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Inventory2024(StoreDevices)](
	[AssetTag] [nvarchar](255) NULL,
	[DeviceName] [nvarchar](255) NULL,
	[SerialNumber] [nvarchar](255) NULL,
	[TypeName] [nvarchar](255) NULL,
	[Status] [nvarchar](255) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Buildings]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Buildings](
	[BuildingID] [int] IDENTITY(1,1) NOT NULL,
	[BuildingName] [nvarchar](100) NULL,
	[Location] [nvarchar](100) NULL,
	[BuildingNameAr] [nvarchar](100) NULL,
	[BStatus] [bit] NOT NULL,
 CONSTRAINT [PK_BRU_Buildings] PRIMARY KEY CLUSTERED 
(
	[BuildingID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Category]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Category](
	[CatId] [int] IDENTITY(1,1) NOT NULL,
	[CategoryName] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_Category] PRIMARY KEY CLUSTERED 
(
	[CatId] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_ComponentDisposal]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_ComponentDisposal](
	[CompDisposalID] [bigint] IDENTITY(1,1) NOT NULL,
	[DeviceID] [int] NULL,
	[LastUserID] [int] NULL,
	[StaffID] [int] NULL,
	[CompSerialNo] [varchar](50) NOT NULL,
	[CompStatus] [varchar](50) NOT NULL,
	[CompType] [varchar](50) NULL,
	[BackupStatus] [varchar](50) NOT NULL,
	[DisposalDate] [date] NULL,
	[Notes] [nvarchar](500) NULL,
PRIMARY KEY CLUSTERED 
(
	[CompDisposalID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Conditions]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Conditions](
	[ConditionID] [int] IDENTITY(1,1) NOT NULL,
	[ConditionName] [nvarchar](max) NULL,
 CONSTRAINT [PK_BRU_Condition] PRIMARY KEY CLUSTERED 
(
	[ConditionID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_ConsumableIssueDetails]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_ConsumableIssueDetails](
	[IssueDetailsID] [bigint] IDENTITY(1,1) NOT NULL,
	[FKIssueMasterID] [bigint] NOT NULL,
	[FKModelID] [int] NOT NULL,
	[IssuedQty] [int] NULL,
 CONSTRAINT [PK_BRU_IssueDetails] PRIMARY KEY CLUSTERED 
(
	[IssueDetailsID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_ConsumableIssueMaster]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_ConsumableIssueMaster](
	[IssueMasterID] [bigint] IDENTITY(1,1) NOT NULL,
	[TicketNo] [nvarchar](100) NULL,
	[FKUpdatedBy] [int] NULL,
	[FKStaffID] [int] NULL,
	[IssueDate] [datetime] NULL,
	[FKBuildingID] [int] NULL,
	[Remarks] [nvarchar](max) NULL,
	[FKStoreID] [int] NULL,
	[FKEmpID] [int] NULL,
 CONSTRAINT [PK_BRU_ConsumableIssueMaster] PRIMARY KEY CLUSTERED 
(
	[IssueMasterID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_ConsumableModel]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_ConsumableModel](
	[ModelID] [int] IDENTITY(1,1) NOT NULL,
	[FKParantModelID] [int] NULL,
	[FKManID] [int] NOT NULL,
	[ModelName] [nvarchar](100) NULL,
	[FKDeviceType] [int] NULL,
	[description] [nvarchar](500) NULL,
	[IsOutDated] [bit] NOT NULL,
	[Price] [nvarchar](50) NULL,
	[ContractType] [nvarchar](50) NULL,
	[Location] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_ConsumableModel] PRIMARY KEY CLUSTERED 
(
	[ModelID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Consumables]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Consumables](
	[ItemID] [int] IDENTITY(1,1) NOT NULL,
	[ItemName] [nvarchar](100) NULL,
	[FKModelID] [int] NULL,
	[Qty] [int] NULL,
	[FKStoreID] [int] NULL,
	[Remarks] [nvarchar](max) NULL,
	[FKUpdatedBy] [int] NULL,
	[FKConditionID] [int] NULL,
	[EntryDate] [datetime] NULL,
	[BatchNo] [bigint] NOT NULL,
	[InvoiceNo] [nvarchar](100) NULL,
	[Verified] [bit] NOT NULL,
	[Description] [nvarchar](max) NULL,
	[FKVendorID] [int] NULL,
	[ManYear] [int] NULL,
	[EOL] [datetime] NULL,
	[WarrantyExpiry] [datetime] NULL,
	[FKPOItemID] [int] NULL,
	[PONumber] [nvarchar](50) NULL,
	[Rack] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_Consumables] PRIMARY KEY CLUSTERED 
(
	[ItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_DeviceMovementDetails]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_DeviceMovementDetails](
	[MovementDetailsID] [bigint] IDENTITY(1,1) NOT NULL,
	[FKMovementMasterID] [bigint] NOT NULL,
	[FKDeviceID] [int] NOT NULL,
 CONSTRAINT [PK_BRU_MovementDetails] PRIMARY KEY CLUSTERED 
(
	[MovementDetailsID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_DeviceMovementMaster]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_DeviceMovementMaster](
	[MovementMasterID] [bigint] IDENTITY(1,1) NOT NULL,
	[FKMovementTypeID] [int] NULL,
	[TicketNo] [nvarchar](100) NULL,
	[FKUpdatedBy] [int] NULL,
	[FKStaffID] [int] NULL,
	[MovementDate] [datetime] NULL,
	[FKBuildingID] [int] NULL,
	[Remarks] [nvarchar](max) NULL,
	[FKStoreID] [int] NULL,
	[FKEmpID] [int] NULL,
	[PurposeID] [int] NULL,
 CONSTRAINT [PK_BRU_DeviceMovementMaster] PRIMARY KEY CLUSTERED 
(
	[MovementMasterID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Devices]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Devices](
	[DeviceID] [int] IDENTITY(1,1) NOT NULL,
	[DeviceName] [nvarchar](100) NULL,
	[DeviceCode] [nvarchar](100) NULL,
	[FKModelID] [int] NULL,
	[SerialNumber] [nvarchar](500) NULL,
	[FKStoreID] [int] NULL,
	[FKStatusID] [int] NULL,
	[Remarks] [nvarchar](max) NULL,
	[FKUpdatedBy] [int] NULL,
	[FKConditionID] [int] NULL,
	[EntryDate] [datetime] NULL,
	[BatchNo] [bigint] NOT NULL,
	[FKEmpID] [int] NULL,
	[AssetTag] [nvarchar](100) NULL,
	[MAC] [nvarchar](100) NULL,
	[Verified] [bit] NOT NULL,
	[Note] [nvarchar](100) NULL,
	[WarrantyEndDate] [date] NULL,
	[LastLocation] [nvarchar](50) NULL,
	[FKPOItemID] [int] NULL,
 CONSTRAINT [PK_BRU_Devices] PRIMARY KEY CLUSTERED 
(
	[DeviceID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_DeviceType]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_DeviceType](
	[TypeID] [int] IDENTITY(1,1) NOT NULL,
	[TypeName] [nvarchar](100) NULL,
	[IsConsumable] [bit] NOT NULL,
	[DeviceGroup] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_DeviceType] PRIMARY KEY CLUSTERED 
(
	[TypeID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Employees]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Employees](
	[EmpID] [int] IDENTITY(1,1) NOT NULL,
	[EmpNameAr] [nvarchar](200) NULL,
	[EmpNameEng] [nvarchar](200) NULL,
	[IdNo] [nvarchar](100) NULL,
	[JobNo] [nvarchar](50) NULL,
	[JobTitle] [nvarchar](100) NULL,
	[Dept] [nvarchar](100) NULL,
	[Section] [nvarchar](100) NULL,
	[Location] [nvarchar](100) NULL,
	[FloorNo] [nvarchar](100) NULL,
	[RoomNo] [nvarchar](100) NULL,
	[TelNo] [nvarchar](100) NULL,
	[Note] [nvarchar](200) NULL,
	[MobileNo] [nvarchar](100) NULL,
	[Email] [nvarchar](200) NULL,
	[Verified] [bit] NULL,
	[EmpStatus] [nvarchar](100) NULL,
	[FKCatId] [int] NULL,
 CONSTRAINT [PK_BRU_Employees] PRIMARY KEY CLUSTERED 
(
	[EmpID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_EmpWatchList]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_EmpWatchList](
	[EmpWatchID] [bigint] IDENTITY(1,1) NOT NULL,
	[EmpID] [int] NOT NULL,
	[StaffID] [int] NOT NULL,
	[Note] [nvarchar](500) NULL,
	[ListNo] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_EmpWatchList] PRIMARY KEY CLUSTERED 
(
	[EmpWatchID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_FollowUp]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_FollowUp](
	[FollowUpID] [int] IDENTITY(1,1) NOT NULL,
	[FKStaffID] [int] NULL,
	[Subject] [nvarchar](100) NULL,
	[SubType] [nvarchar](50) NULL,
	[Priority] [nvarchar](50) NULL,
	[StartDate] [date] NULL,
	[DueDate] [date] NULL,
	[Reminder] [date] NULL,
	[DeadLine] [date] NULL,
	[Status] [nvarchar](50) NULL,
	[Note] [nvarchar](100) NULL,
	[Notification] [int] NULL,
 CONSTRAINT [PK_BRU_FollowUp] PRIMARY KEY CLUSTERED 
(
	[FollowUpID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Inventory]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Inventory](
	[InventoryID] [bigint] IDENTITY(1,1) NOT NULL,
	[JobNo] [nvarchar](100) NULL,
	[EmpName] [nvarchar](100) NULL,
	[FloorNo] [nvarchar](100) NULL,
	[RoomNo] [nvarchar](100) NULL,
	[FkModelID] [int] NULL,
	[SerialNo] [nvarchar](100) NULL,
	[StockDate] [datetime] NULL,
	[TelNo] [nvarchar](100) NULL,
	[Remark] [nvarchar](max) NULL,
	[AssetTag] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_Inventory] PRIMARY KEY CLUSTERED 
(
	[InventoryID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Manufactures]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Manufactures](
	[ManID] [int] IDENTITY(1,1) NOT NULL,
	[ManName] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_Manufactures] PRIMARY KEY CLUSTERED 
(
	[ManID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Models]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Models](
	[ModelID] [int] IDENTITY(1,1) NOT NULL,
	[FKManID] [int] NOT NULL,
	[ModelName] [nvarchar](100) NULL,
	[FKDeviceType] [int] NULL,
	[FKVendorID] [int] NULL,
	[ManYear] [int] NULL,
	[EOL] [datetime] NULL,
	[WarrantyExpiry] [datetime] NULL,
	[Version] [int] NULL,
	[description] [nvarchar](500) NULL,
	[Price] [nvarchar](50) NULL,
	[SW1] [nvarchar](200) NULL,
	[SW2] [nvarchar](200) NULL,
	[IsConfidential] [bit] NULL,
 CONSTRAINT [PK_BRU_Models] PRIMARY KEY CLUSTERED 
(
	[ModelID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]

GO
/****** Object:  Table [dbo].[BRU_MovementTypes]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_MovementTypes](
	[MovementTypeID] [int] IDENTITY(1,1) NOT NULL,
	[MovementTypeName] [nvarchar](100) NOT NULL,
 CONSTRAINT [PK_BRU_MovementTypes] PRIMARY KEY CLUSTERED 
(
	[MovementTypeID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_PurchaseMaster]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_PurchaseMaster](
	[PurchaseMasterID] [bigint] IDENTITY(1,1) NOT NULL,
	[BatchNo] [bigint] NULL,
	[FKUpdatedBy] [int] NULL,
	[PurchaseDate] [datetime] NULL,
	[FKStoreID] [int] NULL,
	[FKVendorID] [int] NULL,
	[DeliveryNote] [nvarchar](50) NULL,
	[WarrantyPeriod] [int] NULL,
	[Remarks] [nvarchar](max) NULL,
	[PONumber] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_PurchaseMaster] PRIMARY KEY CLUSTERED 
(
	[PurchaseMasterID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY] TEXTIMAGE_ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_PurchaseOrderItems]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_PurchaseOrderItems](
	[POItemID] [int] IDENTITY(1,1) NOT NULL,
	[FKPOID] [int] NOT NULL,
	[FKRequestItemID] [int] NOT NULL,
	[QuantityOrdered] [int] NOT NULL,
	[Remarks] [nvarchar](50) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_PurchaseOrders]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_PurchaseOrders](
	[POID] [int] IDENTITY(1,1) NOT NULL,
	[FKRequestID] [int] NULL,
	[SupplierID] [int] NULL,
	[PODate] [date] NULL,
	[PONumber] [nvarchar](50) NULL,
	[ExpectedDeliveryDate] [date] NULL,
	[Status] [nvarchar](50) NULL,
	[TotalAmount] [decimal](12, 2) NULL,
	[Remarks] [nvarchar](50) NULL,
 CONSTRAINT [PK_BRU_PurchaseOrders] PRIMARY KEY CLUSTERED 
(
	[POID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_PurchaseRequestItems]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_PurchaseRequestItems](
	[RequestItemID] [bigint] IDENTITY(1,1) NOT NULL,
	[FKRequestID] [int] NULL,
	[CategoryID] [int] NULL,
	[ItemID] [int] NULL,
	[RequestedQty] [int] NULL,
	[Price] [decimal](18, 0) NULL,
 CONSTRAINT [PK_BRU_PurchaseRequestItems] PRIMARY KEY CLUSTERED 
(
	[RequestItemID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_PurchaseRequests]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_PurchaseRequests](
	[RequestID] [bigint] IDENTITY(1,1) NOT NULL,
	[RequestNo] [nvarchar](20) NULL,
	[RequestDate] [date] NOT NULL,
	[RequestedBy] [int] NULL,
	[Purpose] [nvarchar](50) NULL,
	[Dept] [nvarchar](200) NULL,
	[Note] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_PurchaseRequests] PRIMARY KEY CLUSTERED 
(
	[RequestID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Settings]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Settings](
	[Ver] [nvarchar](10) NULL,
	[Active] [int] NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Staffs]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Staffs](
	[StaffID] [int] IDENTITY(1,1) NOT NULL,
	[StaffName] [nvarchar](100) NULL,
	[JobNumber] [nvarchar](100) NOT NULL,
	[Password] [nvarchar](100) NOT NULL,
	[Rights] [nvarchar](100) NULL,
	[Status] [bit] NULL,
 CONSTRAINT [PK_BRU_Staffs] PRIMARY KEY CLUSTERED 
(
	[StaffID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Status]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Status](
	[StatusID] [int] IDENTITY(1,1) NOT NULL,
	[StatusName] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_Status] PRIMARY KEY CLUSTERED 
(
	[StatusID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_StoreFiles]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_StoreFiles](
	[FileID] [bigint] IDENTITY(1,1) NOT NULL,
	[MovementMasterID] [bigint] NOT NULL,
	[BatchNo] [bigint] NOT NULL,
	[FileName] [nvarchar](255) NOT NULL,
	[FilePath] [nvarchar](1000) NULL,
	[FileType] [nvarchar](50) NOT NULL,
	[UploadedBy] [nvarchar](100) NULL,
	[UploadedDate] [datetime] NOT NULL,
	[TransType] [varchar](20) NOT NULL,
 CONSTRAINT [PK__BRU_Purc__6F0F989FC41A31DE] PRIMARY KEY CLUSTERED 
(
	[FileID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Stores]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Stores](
	[StoreID] [int] IDENTITY(1,1) NOT NULL,
	[FKBuildingID] [int] NOT NULL,
	[StoreName] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_Stores] PRIMARY KEY CLUSTERED 
(
	[StoreID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_TransactionPurpose]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_TransactionPurpose](
	[PurposeID] [int] IDENTITY(1,1) NOT NULL,
	[PurposeName] [nvarchar](100) NOT NULL,
	[Description] [nvarchar](250) NULL,
	[IsActive] [bit] NOT NULL,
PRIMARY KEY CLUSTERED 
(
	[PurposeID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[BRU_Vendors]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[BRU_Vendors](
	[VendorID] [int] IDENTITY(1,1) NOT NULL,
	[VendorName] [nvarchar](100) NULL,
	[ContactNumber] [nvarchar](200) NULL,
	[Email] [nvarchar](100) NULL,
	[ContactPerson] [nvarchar](100) NULL,
	[Note] [nvarchar](100) NULL,
 CONSTRAINT [PK_BRU_Vendors] PRIMARY KEY CLUSTERED 
(
	[VendorID] ASC
)WITH (PAD_INDEX = OFF, STATISTICS_NORECOMPUTE = OFF, IGNORE_DUP_KEY = OFF, ALLOW_ROW_LOCKS = ON, ALLOW_PAGE_LOCKS = ON, OPTIMIZE_FOR_SEQUENTIAL_KEY = OFF) ON [PRIMARY]
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[Procurement]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[Procurement](
	[CompanayName] [nvarchar](100) NOT NULL,
	[Date] [date] NOT NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[StoreEmp]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[StoreEmp](
	[EmpNameEng] [nvarchar](255) NULL,
	[JobNo] [float] NULL,
	[Username] [nvarchar](255) NULL,
	[TelNo] [float] NULL,
	[EmpStatus] [nvarchar](255) NULL
) ON [PRIMARY]
GO
/****** Object:  Table [dbo].[TEMP]    Script Date: 24-Dec-26 2:00:25 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE TABLE [dbo].[TEMP](
	[Description] [nvarchar](255) NULL,
	[UserID] [nvarchar](255) NULL,
	[Owner] [nvarchar](255) NULL,
	[DirectoryNo] [float] NULL
) ON [PRIMARY]
GO

ALTER TABLE [dbo].[MOJ_Buildings] ADD  CONSTRAINT [DF_MOJ_Buildings_BStatus]  DEFAULT ((1)) FOR [BStatus]
GO
ALTER TABLE [dbo].[MOJ_ComponentDisposal] ADD  DEFAULT (getdate()) FOR [DisposalDate]
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel] ADD  CONSTRAINT [DF_MOJ_ConsumableModel_IsOutDated]  DEFAULT ((0)) FOR [IsOutDated]
GO
ALTER TABLE [dbo].[MOJ_Consumables] ADD  CONSTRAINT [DF_MOJ_Consumables_Verified]  DEFAULT ((0)) FOR [Verified]
GO
ALTER TABLE [dbo].[MOJ_Devices] ADD  CONSTRAINT [DF_MOJ_Devices_Verified]  DEFAULT ((0)) FOR [Verified]
GO
ALTER TABLE [dbo].[MOJ_DeviceType] ADD  CONSTRAINT [DF_MOJ_DeviceType_IsConsumable]  DEFAULT ((0)) FOR [IsConsumable]
GO
ALTER TABLE [dbo].[MOJ_Models] ADD  DEFAULT ((0)) FOR [IsConfidential]
GO
ALTER TABLE [dbo].[MOJ_StoreFiles] ADD  CONSTRAINT [DF__MOJ_Purch__Uploa__3CF40B7E]  DEFAULT (getdate()) FOR [UploadedDate]
GO
ALTER TABLE [dbo].[MOJ_StoreFiles] ADD  CONSTRAINT [DF__MOJ_Purch__Trans__3DE82FB7]  DEFAULT ('Device') FOR [TransType]
GO
ALTER TABLE [dbo].[MOJ_TransactionPurpose] ADD  DEFAULT ((1)) FOR [IsActive]
GO
ALTER TABLE [dbo].[MOJ_ComponentDisposal]  WITH CHECK ADD  CONSTRAINT [FK_ComponentDisposal_Device] FOREIGN KEY([DeviceID])
REFERENCES [dbo].[MOJ_Devices] ([DeviceID])
GO
ALTER TABLE [dbo].[MOJ_ComponentDisposal] CHECK CONSTRAINT [FK_ComponentDisposal_Device]
GO
ALTER TABLE [dbo].[MOJ_ComponentDisposal]  WITH CHECK ADD  CONSTRAINT [FK_ComponentDisposal_StaffID] FOREIGN KEY([StaffID])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_ComponentDisposal] CHECK CONSTRAINT [FK_ComponentDisposal_StaffID]
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Buildings] FOREIGN KEY([FKBuildingID])
REFERENCES [dbo].[MOJ_Buildings] ([BuildingID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster] CHECK CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Buildings]
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_ConsumableIssueMaster] FOREIGN KEY([IssueMasterID])
REFERENCES [dbo].[MOJ_ConsumableIssueMaster] ([IssueMasterID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster] CHECK CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_ConsumableIssueMaster]
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Staffs1] FOREIGN KEY([FKStaffID])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster] CHECK CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Staffs1]
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Staffs2] FOREIGN KEY([FKUpdatedBy])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster] CHECK CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Staffs2]
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Stores] FOREIGN KEY([FKStoreID])
REFERENCES [dbo].[MOJ_Stores] ([StoreID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableIssueMaster] CHECK CONSTRAINT [FK_MOJ_ConsumableIssueMaster_MOJ_Stores]
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_DeviceType] FOREIGN KEY([FKDeviceType])
REFERENCES [dbo].[MOJ_DeviceType] ([TypeID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel] CHECK CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_DeviceType]
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_Manufactures] FOREIGN KEY([FKManID])
REFERENCES [dbo].[MOJ_Manufactures] ([ManID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel] CHECK CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_Manufactures]
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_Models] FOREIGN KEY([FKParantModelID])
REFERENCES [dbo].[MOJ_Models] ([ModelID])
GO
ALTER TABLE [dbo].[MOJ_ConsumableModel] CHECK CONSTRAINT [FK_MOJ_ConsumableModel_MOJ_Models]
GO
ALTER TABLE [dbo].[MOJ_Consumables]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Consumables_MOJ_Conditions] FOREIGN KEY([FKConditionID])
REFERENCES [dbo].[MOJ_Conditions] ([ConditionID])
GO
ALTER TABLE [dbo].[MOJ_Consumables] CHECK CONSTRAINT [FK_MOJ_Consumables_MOJ_Conditions]
GO
ALTER TABLE [dbo].[MOJ_Consumables]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Consumables_MOJ_ConsumableModel] FOREIGN KEY([FKModelID])
REFERENCES [dbo].[MOJ_ConsumableModel] ([ModelID])
GO
ALTER TABLE [dbo].[MOJ_Consumables] CHECK CONSTRAINT [FK_MOJ_Consumables_MOJ_ConsumableModel]
GO
ALTER TABLE [dbo].[MOJ_Consumables]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Consumables_MOJ_Staffs] FOREIGN KEY([FKUpdatedBy])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_Consumables] CHECK CONSTRAINT [FK_MOJ_Consumables_MOJ_Staffs]
GO
ALTER TABLE [dbo].[MOJ_Consumables]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Consumables_MOJ_Stores] FOREIGN KEY([FKStoreID])
REFERENCES [dbo].[MOJ_Stores] ([StoreID])
GO
ALTER TABLE [dbo].[MOJ_Consumables] CHECK CONSTRAINT [FK_MOJ_Consumables_MOJ_Stores]
GO
ALTER TABLE [dbo].[MOJ_Consumables]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Consumables_MOJ_Vendors] FOREIGN KEY([FKVendorID])
REFERENCES [dbo].[MOJ_Vendors] ([VendorID])
GO
ALTER TABLE [dbo].[MOJ_Consumables] CHECK CONSTRAINT [FK_MOJ_Consumables_MOJ_Vendors]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementDetails]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementDetails_MOJ_DeviceMovementMaster] FOREIGN KEY([FKMovementMasterID])
REFERENCES [dbo].[MOJ_DeviceMovementMaster] ([MovementMasterID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementDetails] CHECK CONSTRAINT [FK_MOJ_DeviceMovementDetails_MOJ_DeviceMovementMaster]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementDetails]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementDetails_MOJ_Devices] FOREIGN KEY([FKDeviceID])
REFERENCES [dbo].[MOJ_Devices] ([DeviceID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementDetails] CHECK CONSTRAINT [FK_MOJ_DeviceMovementDetails_MOJ_Devices]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Buildings] FOREIGN KEY([FKBuildingID])
REFERENCES [dbo].[MOJ_Buildings] ([BuildingID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Buildings]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_DeviceMovementMaster] FOREIGN KEY([MovementMasterID])
REFERENCES [dbo].[MOJ_DeviceMovementMaster] ([MovementMasterID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_DeviceMovementMaster]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_MovementTypes] FOREIGN KEY([FKMovementTypeID])
REFERENCES [dbo].[MOJ_MovementTypes] ([MovementTypeID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_MovementTypes]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Staffs1] FOREIGN KEY([FKStaffID])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Staffs1]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Staffs2] FOREIGN KEY([FKUpdatedBy])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Staffs2]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Stores] FOREIGN KEY([FKStoreID])
REFERENCES [dbo].[MOJ_Stores] ([StoreID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_MOJ_Stores]
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_DeviceMovementMaster_TransactionPurpose] FOREIGN KEY([PurposeID])
REFERENCES [dbo].[MOJ_TransactionPurpose] ([PurposeID])
GO
ALTER TABLE [dbo].[MOJ_DeviceMovementMaster] CHECK CONSTRAINT [FK_MOJ_DeviceMovementMaster_TransactionPurpose]
GO
ALTER TABLE [dbo].[MOJ_Devices]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Devices_MOJ_Conditions] FOREIGN KEY([FKConditionID])
REFERENCES [dbo].[MOJ_Conditions] ([ConditionID])
GO
ALTER TABLE [dbo].[MOJ_Devices] CHECK CONSTRAINT [FK_MOJ_Devices_MOJ_Conditions]
GO
ALTER TABLE [dbo].[MOJ_Devices]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Devices_MOJ_Models] FOREIGN KEY([FKModelID])
REFERENCES [dbo].[MOJ_Models] ([ModelID])
GO
ALTER TABLE [dbo].[MOJ_Devices] CHECK CONSTRAINT [FK_MOJ_Devices_MOJ_Models]
GO
ALTER TABLE [dbo].[MOJ_Devices]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Devices_MOJ_Staffs] FOREIGN KEY([FKUpdatedBy])
REFERENCES [dbo].[MOJ_Staffs] ([StaffID])
GO
ALTER TABLE [dbo].[MOJ_Devices] CHECK CONSTRAINT [FK_MOJ_Devices_MOJ_Staffs]
GO
ALTER TABLE [dbo].[MOJ_Devices]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Devices_MOJ_Status] FOREIGN KEY([FKStatusID])
REFERENCES [dbo].[MOJ_Status] ([StatusID])
GO
ALTER TABLE [dbo].[MOJ_Devices] CHECK CONSTRAINT [FK_MOJ_Devices_MOJ_Status]
GO
ALTER TABLE [dbo].[MOJ_Devices]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Devices_MOJ_Stores] FOREIGN KEY([FKStoreID])
REFERENCES [dbo].[MOJ_Stores] ([StoreID])
GO
ALTER TABLE [dbo].[MOJ_Devices] CHECK CONSTRAINT [FK_MOJ_Devices_MOJ_Stores]
GO
ALTER TABLE [dbo].[MOJ_Inventory]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Inventory_MOJ_Models] FOREIGN KEY([FkModelID])
REFERENCES [dbo].[MOJ_Models] ([ModelID])
GO
ALTER TABLE [dbo].[MOJ_Inventory] CHECK CONSTRAINT [FK_MOJ_Inventory_MOJ_Models]
GO
ALTER TABLE [dbo].[MOJ_Models]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Models_MOJ_DeviceType] FOREIGN KEY([FKDeviceType])
REFERENCES [dbo].[MOJ_DeviceType] ([TypeID])
GO
ALTER TABLE [dbo].[MOJ_Models] CHECK CONSTRAINT [FK_MOJ_Models_MOJ_DeviceType]
GO
ALTER TABLE [dbo].[MOJ_Models]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Models_MOJ_Manufactures] FOREIGN KEY([FKManID])
REFERENCES [dbo].[MOJ_Manufactures] ([ManID])
GO
ALTER TABLE [dbo].[MOJ_Models] CHECK CONSTRAINT [FK_MOJ_Models_MOJ_Manufactures]
GO
ALTER TABLE [dbo].[MOJ_Models]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Models_MOJ_Vendors] FOREIGN KEY([FKVendorID])
REFERENCES [dbo].[MOJ_Vendors] ([VendorID])
GO
ALTER TABLE [dbo].[MOJ_Models] CHECK CONSTRAINT [FK_MOJ_Models_MOJ_Vendors]
GO
ALTER TABLE [dbo].[MOJ_Stores]  WITH CHECK ADD  CONSTRAINT [FK_MOJ_Stores_MOJ_Buildings] FOREIGN KEY([FKBuildingID])
REFERENCES [dbo].[MOJ_Buildings] ([BuildingID])
GO
ALTER TABLE [dbo].[MOJ_Stores] CHECK CONSTRAINT [FK_MOJ_Stores_MOJ_Buildings]
GO
/****** Object:  StoredProcedure [dbo].[ChangeCorruptedModels]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[ChangeCorruptedModels]

--Code To see Corrupted Models after changing Model
as
select DeviceID, DeviceName, C.ManName + ' - ' + B.ModelName   -- this sentence is for testing devices with wrong device name
from MOJ_Devices A 
inner join MOJ_Models B On A.FKModelID =b.ModelID  inner join MOJ_Manufactures C on B.FKManID =c.ManID 
where a.DeviceName <>C.ManName + ' - ' + B.ModelName

--Code to fix 
 update MOJ_Devices set DeviceName = C.ManName + ' - ' + B.ModelName
--select DeviceID, DeviceName, C.ManName + ' - ' + B.ModelName   -- this sentence is for testing devices with wrong device name
from MOJ_Devices A 
inner join MOJ_Models B On A.FKModelID =b.ModelID  inner join MOJ_Manufactures C on B.FKManID =c.ManID 
where a.DeviceName <>C.ManName + ' - ' + B.ModelName

GO
/****** Object:  StoredProcedure [dbo].[CheckComponentDisposalTransaction]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[CheckComponentDisposalTransaction]
    @Keyword NVARCHAR(50) = NULL  -- Search keyword
AS
BEGIN
    -- Validate that the keyword is provided
    IF @Keyword IS NULL
    BEGIN
        RAISERROR ('Keyword cannot be null', 16, 1);
        RETURN;
    END

    -- Select the DeviceID based on the provided keyword
    SELECT DISTINCT md.DeviceID
    FROM MOJ_ComponentDisposal md
    INNER JOIN MOJ_Devices d ON md.DeviceID = d.DeviceID
    WHERE d.SerialNumber = @Keyword
       OR d.AssetTag = @Keyword
       OR d.DeviceCode = @Keyword;
END;
GO
/****** Object:  StoredProcedure [dbo].[DeleteConsumableTransaction]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[DeleteConsumableTransaction] 
 @FKIssueMasterID as bigint
 ,@FKModelID as bigint
 as
delete from MOJ_ConsumableIssueDetails
where FKIssueMasterID =@FKIssueMasterID and FKModelID =@FKModelID

if ((SELECT count (*) FROM MOJ_ConsumableIssueDetails where FKIssueMasterID =@FKIssueMasterID) =0)
	delete  FROM   MOJ_ConsumableIssueMaster WHERE IssueMasterID =@FKIssueMasterID

GO
/****** Object:  StoredProcedure [dbo].[DeleteDanglingMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[DeleteDanglingMaster] 
 @FKMovementMasterID as bigint
 as
if ((SELECT count (*) FROM MOJ_DeviceMovementDetails where FKMovementMasterID =@FKMovementMasterID) =0)
	delete  FROM MOJ_DeviceMovementMaster WHERE MovementMasterID =@FKMovementMasterID


GO
/****** Object:  StoredProcedure [dbo].[DeleteEmpWatchList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[DeleteEmpWatchList] 
 @EmpWatchID as int
 
 as
delete from MOJ_EmpWatchList 
where EmpWatchID=@EmpWatchID  

/******if ((SELECT count (*) FROM MOJ_EmpWatchList where EmpWatchID =@EmpWatchID) =0)******/
	delete  FROM MOJ_EmpWatchList  WHERE EmpWatchID =@EmpWatchID

GO
/****** Object:  StoredProcedure [dbo].[DeletePRDetail]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[DeletePRDetail]
    @RequestItemID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM MOJ_PurchaseRequestItems
    WHERE RequestItemID = @RequestItemID;
END
GO
/****** Object:  StoredProcedure [dbo].[DeletePurchaseFiles]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[DeletePurchaseFiles]
    @FileID BIGINT
AS
BEGIN
    DELETE FROM MOJ_PurchaseFiles WHERE FileID = @FileID
END
GO
/****** Object:  StoredProcedure [dbo].[DeletePurchaseRequest]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create  PROCEDURE [dbo].[DeletePurchaseRequest]
    @RequestID INT
AS
BEGIN
    -- First, delete child records (items) to avoid FK constraint violation
    DELETE FROM MOJ_PurchaseRequestItems
    WHERE FKRequestID = @RequestID;

    -- Then, delete the main request record
    DELETE FROM MOJ_PurchaseRequests
    WHERE RequestID = @RequestID;

    -- Optional: Return the number of rows affected
    SELECT @@ROWCOUNT AS 'RowsAffected';
END
GO
/****** Object:  StoredProcedure [dbo].[DeletePurchaseRequestItemsByRequestID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[DeletePurchaseRequestItemsByRequestID]
    @RequestID INT
AS
BEGIN
    SET NOCOUNT ON;

    DELETE FROM MOJ_PurchaseRequestItems
    WHERE FKRequestID = @RequestID;
END
GO
/****** Object:  StoredProcedure [dbo].[DeleteSubject]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[DeleteSubject]
@SubjectID INT
AS
BEGIN
    DELETE FROM MOJ_FollowUp
    WHERE FollowUpID = @SubjectID
END
GO
/****** Object:  StoredProcedure [dbo].[DeleteTransaction]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create proc [dbo].[DeleteTransaction] 
 @FKMovementMasterID as bigint
 ,@FKDeviceID as bigint
 as
delete from MOJ_DeviceMovementDetails 
where FKMovementMasterID=@FKMovementMasterID and FKDeviceID=@FKDeviceID

if ((SELECT count (*) FROM MOJ_DeviceMovementDetails where FKMovementMasterID =@FKMovementMasterID) =0)
	delete  FROM MOJ_DeviceMovementMaster WHERE MovementMasterID =@FKMovementMasterID

GO
/****** Object:  StoredProcedure [dbo].[GetBatchEmpAttnList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[GetBatchEmpAttnList]
   @StaffID int
 as 
  
select DISTINCT ListNo  from MOJ_EmpWatchList where StaffID=@StaffID




 
GO
/****** Object:  StoredProcedure [dbo].[GetBuilding]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetBuilding] 
as 
select BuildingID,BuildingName from dbo.MOJ_Buildings order by BuildingName asc




GO
/****** Object:  StoredProcedure [dbo].[GetByBatchPurchaseFiles]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetByBatchPurchaseFiles]
    @BatchNo BIGINT,
    @TransType VARCHAR(20)
AS
BEGIN
    SELECT FileName, FilePath
    FROM dbo.MOJ_StoreFiles
    WHERE BatchNo = @BatchNo
      AND TransType = @TransType
    ORDER BY UploadedDate DESC
END
GO
/****** Object:  StoredProcedure [dbo].[GetCategory]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[GetCategory] 
as 
select CatId,CategoryName from MOJ_Category
GO
/****** Object:  StoredProcedure [dbo].[GetCompDespList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetCompDespList]
    @CompDisposalID BIGINT = NULL, -- Optional parameter
    @DeviceID INT = NULL           -- Optional parameter
AS
BEGIN
    SET NOCOUNT ON;

    -- Validate that at least one parameter is provided
    IF @CompDisposalID IS NULL AND @DeviceID IS NULL
    BEGIN
        -- Return empty result set or raise an error if no parameters are provided
        SELECT * 
        FROM MOJ_ComponentDisposal
        WHERE 1 = 0; -- Always false to return an empty result set
        RETURN;
    END

    -- Query based on provided parameters
    SELECT CompDisposalID as ID,DisposalDate,CompType as ComponentName,CompSerialNo as SerialNo,CompStatus as Status,BackupStatus,MOJ_Staffs.StaffName
    FROM MOJ_ComponentDisposal Inner join
	MOJ_Employees on MOJ_ComponentDisposal.LastUserID=MOJ_Employees.EmpID inner join
	MOJ_Staffs on MOJ_ComponentDisposal.StaffID=MOJ_Staffs.StaffID

    WHERE (@CompDisposalID IS NULL OR CompDisposalID = @CompDisposalID)
      AND (@DeviceID IS NULL OR DeviceID = @DeviceID)
    ORDER BY CompType;
END;
GO
/****** Object:  StoredProcedure [dbo].[GetConditions]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetConditions] 
as 
 select ConditionID,ConditionName  from dbo.MOJ_Conditions

GO
/****** Object:  StoredProcedure [dbo].[GetConsTypeList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[GetConsTypeList]
as
SELECT TypeID,TypeName from dbo.MOJ_DeviceType where IsConsumable=1 order by TypeName asc


GO
/****** Object:  StoredProcedure [dbo].[GetConsumableBalanceByPONO]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetConsumableBalanceByPONO]
    @PoNo NVARCHAR(20)
AS
DECLARE @PONumber NVARCHAR(50) = 'COA-5-QCS'; -- 🔹 your PO number here
SELECT 
    PO.PONumber,
    V.VendorName AS SupplierName,
    CM.ModelName,
    POI.POItemID,
    POI.QuantityOrdered,
    ISNULL(SUM(C.Qty), 0) AS DeliveredQty,
    (POI.QuantityOrdered - ISNULL(SUM(C.Qty), 0)) AS BalanceQty
FROM MOJ_PurchaseOrderItems POI
INNER JOIN MOJ_PurchaseOrders PO 
    ON POI.FKPOID = PO.POID
INNER JOIN MOJ_Vendors V 
    ON PO.SupplierID = V.VendorID
INNER JOIN MOJ_PurchaseRequestItems PRI
    ON POI.FKRequestItemID = PRI.RequestItemID
INNER JOIN MOJ_ConsumableModel CM
    ON PRI.ItemID = CM.ModelID
LEFT JOIN MOJ_Consumables C 
    ON POI.POItemID = C.FKPOItemID
WHERE PO.PONumber = @PONumber
  AND PRI.CategoryID = 2
GROUP BY PO.PONumber, V.VendorName, CM.ModelName, POI.POItemID, POI.QuantityOrdered
ORDER BY POI.POItemID;
GO
/****** Object:  StoredProcedure [dbo].[GetConsumableInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetConsumableInfo]
    @Keyword NVARCHAR(300)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        CM.ModelID,
        dbo.MOJ_Manufactures.ManName + ' - ' + MM.ModelName AS ParentModel,
        CM.ModelName AS ConsumableModel,
        dbo.MOJ_DeviceType.TypeName AS TypeName,
        CM.Price,
        CM.Location,
		CASE 
    WHEN CM.ContractType is null THEN 'Normal'
	else
	cm.ContractType
    END AS ContractType,
        -- Calculate Stock and SixMIssued
        Stock,
        SixMIssued,

        -- Calculate MAvg (6-month average issued quantity)
        ISNULL((
            SELECT CAST(ROUND(AVG(M.qty), 0) AS INT)
            FROM (
                SELECT
                    ID.FKModelID,
                    DATEADD(month, DATEDIFF(month, 0, IM.IssueDate), 0) AS mon,
                    SUM(CAST(ID.IssuedQty AS DECIMAL)) AS qty
                FROM
                    dbo.MOJ_ConsumableIssueDetails ID
                INNER JOIN dbo.MOJ_ConsumableIssueMaster IM ON ID.FKIssueMasterID = IM.IssueMasterID
                WHERE
                    IM.IssueDate < DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
                    AND ID.FKModelID = CM.ModelID
                GROUP BY
                    ID.FKModelID, DATEADD(month, DATEDIFF(month, 0, IM.IssueDate), 0)
            ) M
        ), 0) AS MAvg,

        -- Calculate Safety Stock Level (rounded to integer)
        ISNULL(CAST(ROUND((
            SELECT AVG(ID.IssuedQty) * 3 + 1.645 * STDEVP(ID.IssuedQty) -- Assuming 95% service level (Z-value = 1.645)
            FROM dbo.MOJ_ConsumableIssueDetails ID
            INNER JOIN dbo.MOJ_ConsumableIssueMaster IM ON ID.FKIssueMasterID = IM.IssueMasterID
            WHERE ID.FKModelID = CM.ModelID
        ), 0) AS INT), 0) AS SafetyStock,

        -- Calculate Order Quantity
        CASE
            WHEN Stock < SixMIssued THEN
                SixMIssued - Stock
            ELSE
                0
        END AS OrderQty,

        -- Calculate Total Purchase Quantity
        ISNULL((
            SELECT SUM(C.Qty)
            FROM dbo.MOJ_Consumables C
            WHERE C.FKModelID = CM.ModelID
        ), 0) AS TotalPurchaseQty,

        -- Calculate total issued count from MOJ_Devices
        ISNULL((
            SELECT COUNT(D.DeviceID)
            FROM dbo.MOJ_Devices D
            WHERE D.FKModelID = CM.FKParantModelID
            AND D.FKStatusID = 2
        ), 0) AS IssuedPModel
    FROM
        dbo.MOJ_ConsumableModel CM
    INNER JOIN dbo.MOJ_DeviceType ON CM.FKDeviceType = dbo.MOJ_DeviceType.TypeID
    INNER JOIN dbo.MOJ_Manufactures ON CM.FKManID = dbo.MOJ_Manufactures.ManID
    INNER JOIN dbo.MOJ_Models MM ON CM.FKParantModelID = MM.ModelID
    CROSS APPLY (
        SELECT
            ISNULL((
                SELECT SUM(C.Qty)
                FROM dbo.MOJ_Consumables C
                WHERE C.FKModelID = CM.ModelID
            ), 0) - ISNULL((
                SELECT SUM(ID.IssuedQty)
                FROM dbo.MOJ_ConsumableIssueDetails ID
                INNER JOIN dbo.MOJ_ConsumableIssueMaster IM ON ID.FKIssueMasterID = IM.IssueMasterID
                WHERE ID.FKModelID = CM.ModelID
            ), 0) AS Stock
    ) AS StockSubquery
    CROSS APPLY (
        SELECT
            ISNULL((
                SELECT SUM(ID.IssuedQty)
                FROM dbo.MOJ_ConsumableIssueDetails ID
                INNER JOIN dbo.MOJ_ConsumableIssueMaster IM ON ID.FKIssueMasterID = IM.IssueMasterID
                WHERE IM.IssueDate < DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)
                AND IM.IssueDate > DATEADD(month, DATEDIFF(month, 0, DATEADD(MM, -6, GETDATE())), 0)
                AND ID.FKModelID = CM.ModelID
            ), 0) AS SixMIssued
    ) AS SixMIssuedSubquery
    WHERE
        CM.IsOutDated = 0
        AND (MM.ModelName LIKE '%' + @Keyword + '%' OR CM.ModelName LIKE '%' + @Keyword + '%');
END;
GO
/****** Object:  StoredProcedure [dbo].[GetConsumableModelList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[GetConsumableModelList]
@PModelID int=null
as
SELECT     MOJ_ConsumableModel.ModelID, MOJ_ConsumableModel.FKManID,MOJ_ConsumableModel.FKParantModelID, MOJ_Manufactures.ManName + ' - ' +  MOJ_ConsumableModel.ModelName AS ModelName  

FROM         MOJ_ConsumableModel INNER JOIN
                       MOJ_Manufactures ON MOJ_ConsumableModel.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_Models ON MOJ_ConsumableModel.FKParantModelID =MOJ_Models.ModelID
					  left join (select FKModelID  , sum (Qty ) -ISNULL( (select sum  (b.IssuedQty ) from MOJ_ConsumableIssueMaster a inner join MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID where  b.FKModelID = MOJ_Consumables .FKModelID  group by FKModelID ),0) Qty
 from MOJ_Consumables group by FKModelID ) stock on MOJ_ConsumableModel.ModelID=stock.FKModelID
					   WHERE (@PModelID is null or MOJ_Models.ModelID =@PModelID  )
					  order by MOJ_Manufactures.ManName ,MOJ_ConsumableModel.FKParantModelID,MOJ_ConsumableModel.FKDeviceType


	 --SELECT     MOJ_ConsumableModel.ModelID, MOJ_ConsumableModel.FKManID,MOJ_ConsumableModel.FKParantModelID, MOJ_Manufactures.ManName + ' - ' + MOJ_ConsumableModel.ModelName + ' - ' + cast(ISNULL (stock.Qty ,0) as nvarchar(10) ) AS ModelName
GO
/****** Object:  StoredProcedure [dbo].[GetConsumableModelListByType]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[GetConsumableModelListByType]
@TypeID int=null
as
SELECT     MOJ_ConsumableModel.ModelID, MOJ_ConsumableModel.FKManID,MOJ_ConsumableModel.FKParantModelID, MOJ_Manufactures.ManName + ' - ' +  MOJ_ConsumableModel.ModelName AS ModelName  

FROM         MOJ_ConsumableModel INNER JOIN
                       MOJ_Manufactures ON MOJ_ConsumableModel.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_Models ON MOJ_ConsumableModel.FKParantModelID =MOJ_Models.ModelID
					  left join (select FKModelID  , sum (Qty ) -ISNULL( (select sum  (b.IssuedQty ) from MOJ_ConsumableIssueMaster a inner join MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID where  b.FKModelID = MOJ_Consumables .FKModelID  group by FKModelID ),0) Qty
 from MOJ_Consumables group by FKModelID ) stock on MOJ_ConsumableModel.ModelID=stock.FKModelID
					   WHERE (@TypeID is null or MOJ_ConsumableModel.FKDeviceType  =@TypeID )
					  order by MOJ_Manufactures.ManName , MOJ_ConsumableModel.FKParantModelID,MOJ_ConsumableModel.FKDeviceType


	 --SELECT     MOJ_ConsumableModel.ModelID, MOJ_ConsumableModel.FKManID,MOJ_ConsumableModel.FKParantModelID, MOJ_Manufactures.ManName + ' - ' + MOJ_ConsumableModel.ModelName + ' - ' + cast(ISNULL (stock.Qty ,0) as nvarchar(10) ) AS ModelName
GO
/****** Object:  StoredProcedure [dbo].[GetConsumablePrice]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetConsumablePrice]
@ModelID INT
AS
 
SELECT isnull(Price ,0)
FROM MOJ_ConsumableModel
WHERE ModelID = @ModelID;
GO
/****** Object:  StoredProcedure [dbo].[GetConsumablesModelsByPO]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetConsumablesModelsByPO]
    @PONumber NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        cm.ModelID,
        man1.ManName + ' - ' + cm.ModelName AS ModelName,         -- Consumable model name with manufacturer
        v.VendorID,
        v.VendorName,
        man2.ManName + ' - ' + pm.ModelName AS ParentModelName     -- Parent model name with manufacturer
    FROM
        MOJ_PurchaseOrders p
        INNER JOIN MOJ_Vendors v ON p.SupplierID = v.VendorID
        INNER JOIN MOJ_PurchaseOrderItems poi ON p.POID = poi.FKPOID
        INNER JOIN MOJ_PurchaseRequestItems pri ON poi.FKRequestItemID = pri.RequestItemID
        INNER JOIN MOJ_ConsumableModel cm ON pri.ItemID = cm.ModelID
        LEFT JOIN MOJ_Manufactures man1 ON cm.FKManID = man1.ManID
        LEFT JOIN MOJ_Models pm ON cm.FKParantModelID = pm.ModelID
        LEFT JOIN MOJ_Manufactures man2 ON pm.FKManID = man2.ManID
    WHERE
        p.PONumber = @PONumber
        AND pri.CategoryID = 2  -- Only consumables
    ORDER BY
        man1.ManName,
        cm.ModelName
END
GO
/****** Object:  StoredProcedure [dbo].[GetConsumablesPurchase]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE  proc [dbo].[GetConsumablesPurchase]
@ItemID int = null,
@ModelId int =null,
@BatchNo bigint =null
  AS

   SELECT FKModelID,ItemName,Qty,EntryDate,InvoiceNo,description,ManYear,EOL , WarrantyExpiry ,Remarks,MOJ_Staffs.StaffName,FKVendorID,PONumber from   dbo . MOJ_Consumables
INNER JOIN MOJ_Staffs on MOJ_Consumables.FKUpdatedBy=MOJ_Staffs.StaffID  where BatchNo=@BatchNo

--SELECT FKModelID,ItemName,Qty,EntryDate,InvoiceNo,description,ManYear,EOL , WarrantyExpiry ,Remarks,FKUpdatedBy,FKVendorID,PONumber from   dbo . MOJ_Consumables  where BatchNo=@BatchNo

 
 
GO
/****** Object:  StoredProcedure [dbo].[GetDepartments]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetDepartments] 
as 
select distinct  Dept  from dbo.MOJ_Employees where dept IS NOT NULL and DATALENGTH(Dept) > 0 



GO
/****** Object:  StoredProcedure [dbo].[GetDeviceBalanceByPONO]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetDeviceBalanceByPONO]
    @PoNo NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT
        b.POItemID,
        c.ItemID,
        b.QuantityOrdered AS OrderedQty,
        ISNULL(d.ReceivedCount, 0) AS ReceivedQty,
        b.QuantityOrdered - ISNULL(d.ReceivedCount, 0) AS RemainingQty
    FROM 
        MOJ_PurchaseOrders a
        INNER JOIN MOJ_PurchaseOrderItems b ON a.POID = b.FKPOID
        INNER JOIN MOJ_PurchaseRequestItems c ON b.FKRequestItemID = c.RequestItemID
        LEFT JOIN (
            SELECT 
                FKPOItemID, 
                COUNT(*) AS ReceivedCount
            FROM 
                MOJ_Devices
            WHERE 
                FKPOItemID IS NOT NULL
            GROUP BY 
                FKPOItemID
        ) d ON b.POItemID = d.FKPOItemID
    WHERE 
        a.PONumber = @PoNo
        AND c.CategoryID = 1 -- Device category
END
GO
/****** Object:  StoredProcedure [dbo].[GetDeviceHistory]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--GetDeviceHistory 1
CREATE proc [dbo].[GetDeviceHistory]
@DeviceID int
AS
SELECT     MM.MovementMasterID, MM.TicketNo, MM.MovementDate, B.BuildingName, 
		S.StaffName, S.JobNumber, MT.MovementTypeName, MM.Remarks
FROM         MOJ_DeviceMovementMaster AS MM INNER JOIN
                      MOJ_DeviceMovementDetails AS MD ON MM.MovementMasterID = MD.FKMovementMasterID INNER JOIN
                      MOJ_MovementTypes AS MT ON MM.FKMovementTypeID = MT.MovementTypeID INNER JOIN
                      MOJ_Staffs AS S ON MM.FKStaffID = S.StaffID INNER JOIN
                      MOJ_Buildings AS B ON MM.FKBuildingID = B.BuildingID
WHERE MD.FKDeviceID =@DeviceID

GO
/****** Object:  StoredProcedure [dbo].[GetDeviceInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetDeviceInfo]
@KeyWord nvarchar(100)
AS
SELECT     MOJ_Devices.DeviceID, MOJ_Devices.DeviceCode, MOJ_Devices.DeviceName, MOJ_Devices.SerialNumber, MOJ_Devices.FKStatusID,MOJ_Devices.AssetTag,MOJ_Devices.Verified,MOJ_Devices.Note,MOJ_Devices.LastLocation, MOJ_Models.ModelID,MOJ_Models.ModelName,MOJ_Models.Price, MOJ_Models.ManYear, 
                      MOJ_Devices.WarrantyEndDate  WarrantyExpiry,MOJ_DeviceType.TypeName, MOJ_Status.StatusName, MOJ_Conditions.ConditionName, MOJ_Stores.StoreName, MOJ_Buildings.BuildingName, MOJ_Vendors.VendorName, 
                      MOJ_Vendors.ContactNumber, MOJ_Vendors.Email, MOJ_Vendors.ContactPerson, MOJ_Devices.Remarks, MOJ_Devices.EntryDate, MOJ_Devices.BatchNo,MOJ_Staffs.StaffName,
					  ISNULL(LStoreName,'') LStoreName,ISNULL(LBuildingName,ISNULL(OUTBuildingName,MOJ_Buildings.BuildingName) ) LBuildingName ,isnull (m.JobNo +'-'+ m.EmpNameAr,'') as Custodian
FROM         MOJ_Devices left JOIN
					  MOJ_PurchaseMaster ON MOJ_Devices.BatchNo =MOJ_PurchaseMaster .BatchNo INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID INNER JOIN
                      MOJ_Stores ON MOJ_Devices.FKStoreID = MOJ_Stores.StoreID INNER JOIN
                      MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID INNER JOIN
					  MOJ_Staffs on MOJ_Devices.FKUpdatedBy=MOJ_Staffs.StaffID inner join
                      MOJ_Conditions ON MOJ_Devices.FKConditionID = MOJ_Conditions.ConditionID INNER JOIN
                      MOJ_Buildings ON MOJ_Stores.FKBuildingID = MOJ_Buildings.BuildingID LEFT OUTER JOIN
                      MOJ_Vendors ON MOJ_PurchaseMaster.FKVendorID = MOJ_Vendors.VendorID
					  left join (
								select FKDeviceID, StoreName LStoreName, b.BuildingName LBuildingName, tb.BuildingName OUTBuildingName from dbo.MOJ_DeviceMovementMaster M
								 inner join dbo.MOJ_DeviceMovementDetails D on M.MovementMasterID=D.FKMovementMasterID
								 left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
								 left join MOJ_Stores S on m.FKStoreID = s.StoreID 
								 left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
								 where d.MovementDetailsID in (select max(MovementDetailsID ) LastTrans 
								 from dbo.MOJ_DeviceMovementDetails D
								group by FKDeviceID)
					) DeviceTranc on  MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID
					left join MOJ_Employees M on m.EmpID=MOJ_Devices.FKEmpID
where SerialNumber = @KeyWord  or DeviceCode = @KeyWord or AssetTag = @KeyWord
-- or AssetTag like '%' + @KeyWord + '%'



GO
/****** Object:  StoredProcedure [dbo].[GetDeviceModelsByPO]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetDeviceModelsByPO]
    @PONumber NVARCHAR(20)
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        m.ModelID,
        manu.ManName + ' - ' + m.ModelName AS ModelName,
        dt.TypeName,
        v.VendorID,
        v.VendorName
    FROM
        MOJ_PurchaseOrders p
        INNER JOIN MOJ_Vendors v ON p.SupplierID = v.VendorID
        INNER JOIN MOJ_PurchaseOrderItems poi ON p.POID = poi.FKPOID
        INNER JOIN MOJ_PurchaseRequestItems pri ON poi.FKRequestItemID = pri.RequestItemID
        INNER JOIN MOJ_Models m ON pri.ItemID = m.ModelID
        INNER JOIN MOJ_Manufactures manu ON m.FKManID = manu.ManID
        INNER JOIN MOJ_DeviceType dt ON m.FKDeviceType = dt.TypeID
    WHERE
        p.PONumber = @PONumber
        AND pri.CategoryID = 1  
    ORDER BY
        manu.ManName,
        m.ModelName
END
GO
/****** Object:  StoredProcedure [dbo].[GetDevicePrice]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetDevicePrice]
@ModelID INT
AS
 
SELECT isnull(Price ,0)
FROM MOJ_Models
WHERE ModelID = @ModelID;
GO
/****** Object:  StoredProcedure [dbo].[GetDueReminders]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetDueReminders]
@FKStaffID as int 
AS

    -- Select records where the DueDate is earlier or equal to the current date/time
    SELECT Subject, DueDate    FROM MOJ_FollowUp    WHERE DueDate <= GETDATE() and FKStaffID=@FKStaffID;
 
GO
/****** Object:  StoredProcedure [dbo].[GetEmp]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[GetEmp]
as 
select EmpID, EmpNameAr+' - '+ ISNULL(JobNo,'0') +' ' as EmpNameAr  from [dbo].[MOJ_Employees]  order by JobNo desc
 
GO
/****** Object:  StoredProcedure [dbo].[GetEmpAssets]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[GetEmpAssets] 
@Keyword nvarchar(100) 
as 

SELECT     MOJ_Devices.DeviceID,MOJ_Devices.DeviceCode,MOJ_Devices.AssetTag, MOJ_Devices.DeviceName, 
MOJ_Devices.SerialNumber,MOJ_DeviceType.TypeName, FORMAT(ISNULL(DeviceTranc.MovementDate, MOJ_Devices.EntryDate), 'dd-MM-yyyy') AS LastIssueDate,ISNULL(OUTBuildingName,MOJ_Buildings.BuildingName) BuildingName,MOJ_Devices.Verified ,MOJ_Devices.note

FROM         MOJ_Devices inner join MOJ_Employees on FKEmpID=EmpID INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID INNER JOIN
                      MOJ_Stores ON MOJ_Devices.FKStoreID = MOJ_Stores.StoreID INNER JOIN
                      MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID INNER JOIN
                      MOJ_Conditions ON MOJ_Devices.FKConditionID = MOJ_Conditions.ConditionID INNER JOIN
                      MOJ_Buildings ON MOJ_Stores.FKBuildingID = MOJ_Buildings.BuildingID LEFT OUTER JOIN
                      MOJ_Vendors ON MOJ_Models.FKVendorID = MOJ_Vendors.VendorID
					  left join (
								select FKDeviceID, StoreName LStoreName, b.BuildingName LBuildingName, tb.BuildingName OUTBuildingName,M.MovementDate from dbo.MOJ_DeviceMovementMaster M
								 inner join dbo.MOJ_DeviceMovementDetails D on M.MovementMasterID=D.FKMovementMasterID
								 left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
								 left join MOJ_Stores S on m.FKStoreID = s.StoreID 
								 left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
								 where d.MovementDetailsID in (select max(MovementDetailsID ) LastTrans 
								 from dbo.MOJ_DeviceMovementDetails D
								group by FKDeviceID)

					) DeviceTranc on  MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID

where [IdNo]=@Keyword or [JobNo]=@Keyword or [EmpNameAr] like N'%'+ @Keyword + '%' or [EmpNameEng] like '%'+ @Keyword + '%'
order by DeviceTranc.MovementDate asc ,MOJ_Devices.EntryDate




GO
/****** Object:  StoredProcedure [dbo].[GetEmpAttnList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE proc  [dbo].[GetEmpAttnList]
@Keyword nvarchar(100)=null
 
as 
select EmpID,IdNo,JobNo,EmpNameAr,TelNo,Dept,TransactionDate,ISPresentToday   from dbo.[MOJ_EmpAttendance]
where (@Keyword is null or [IdNo]=@Keyword or [JobNo]=replace(substring(@Keyword,charindex('n',@Keyword)+1,len(@Keyword)-charindex('N',@Keyword)),'LAP','') or [EmpNameAr] like N'%'+ @Keyword or [Dept] like N'%'+ @Keyword )
ORDER BY TransactionDate desc
  



GO
/****** Object:  StoredProcedure [dbo].[GetEmpAttnWatchList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc  [dbo].[GetEmpAttnWatchList]
@StaffId int,
@ListNo nvarchar(100) 
as 
select EmpWatchID,a.EmpID,IdNo,JobNo,EmpNameAr,TelNo,ltrim(rtrim(FloorNo)) +'-' + ltrim(rtrim(RoomNo)) Office,TransactionDate,ISPresentToday,Note  
from dbo.[MOJ_EmpAttendance] a inner join (select * from [dbo].[MOJ_EmpWatchList] x where x.[StaffID] =@StaffId and x.[ListNo]=@listno)b  on a.EmpID =b.[EmpID]

/*ORDER BY TransactionDate desc******/
/* If you want to see job title of these employees just add job title in select   */
GO
/****** Object:  StoredProcedure [dbo].[GetEmpList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--exec GetEmpList '99'
CREATE proc [dbo].[GetEmpList] 
@Keyword nvarchar(100)=null
 
as 
select EmpID,IdNo,JobNo,EmpNameAr  ,EmpNameEng,JobTitle,Dept,Section,Location,FloorNo,RoomNo,TelNo,Note,MobileNo,lower(Email) Email,EmpStatus,Verified,FKCatId  from [dbo].[MOJ_Employees]
where (@Keyword is null or [IdNo]=@Keyword or [JobNo]=substring(@Keyword,charindex('n',@Keyword)+1,len(@Keyword)-charindex('N',@Keyword)) or  [Email] like  @Keyword + '%' or [TelNo]=@Keyword or [MobileNo]=@Keyword  or [EmpNameAr] like N'%'+ @Keyword + '%' or [EmpNameEng] like '%'+ @Keyword + '%'
or [Dept] like N'%'+ @Keyword + '%' or  rtrim(isnull(FloorNo,''))+rtrim(isnull(RoomNo,''))  = @Keyword  or EmpID in (select d.FKEmpID from MOJ_Devices D where SerialNumber = substring(@Keyword,charindex(':',@Keyword)+1,len(@Keyword)-charindex(':',@Keyword))  or DeviceCode=@Keyword or AssetTag=@Keyword )) 

GO
/****** Object:  StoredProcedure [dbo].[GetEmpListByTicket]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--exec GetEmpListByTicket 'IM172'
create proc [dbo].[GetEmpListByTicket] 
@Keyword nvarchar(100)=null
as 


select EmpID FKEmpID ,ISNULL(dbo.GetTockenList(EmpID),'') Tickets 
into #TicketList
from [MOJ_Employees]

select EmpID,IdNo,JobNo,EmpNameAr  ,EmpNameEng,JobTitle,Dept,Section,Location,FloorNo,RoomNo,TelNo,Note,MobileNo,Email,Verified   from [dbo].[MOJ_Employees] inner join #TicketList on EmpID =FKEmpID 
where Tickets  like N'%'+ @Keyword + '%' 
--or Tickets like N'%'+ @Keyword + '%' 

--EmpID,EmpNameAr,EmpNameEng,[IdNo],[JobNo],[JobTitle],[Dept] ,[Section]
--where SerialNumber like '%'+ @Keyword + '%'
--EmpNameAr+'( '+jobno+') ' EmpNameAr 





GO
/****** Object:  StoredProcedure [dbo].[GetEmpStatus]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create proc  [dbo].[GetEmpStatus] 
as 
select distinct  EmpStatus  from dbo.MOJ_Employees where EmpStatus IS NOT NULL and DATALENGTH(EmpStatus) > 0 




GO
/****** Object:  StoredProcedure [dbo].[GetEmpTransactionHistory]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[GetEmpTransactionHistory]
@EmpID int
AS
SELECT     MM.MovementMasterID, MM.TicketNo, MM.MovementDate, B.BuildingName, 
		S.StaffName, S.JobNumber, MT.MovementTypeName, MM.Remarks
FROM         MOJ_DeviceMovementMaster AS MM INNER JOIN
                      --MOJ_DeviceMovementDetails AS MD ON MM.MovementMasterID = MD.FKMovementMasterID INNER JOIN
                      MOJ_MovementTypes AS MT ON MM.FKMovementTypeID = MT.MovementTypeID INNER JOIN
                      MOJ_Staffs AS S ON MM.FKStaffID = S.StaffID INNER JOIN
                      MOJ_Buildings AS B ON MM.FKBuildingID = B.BuildingID
WHERE MM.FKEmpID =@EmpID



GO
/****** Object:  StoredProcedure [dbo].[GetFilesByMovementMasterID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 
Create PROCEDURE [dbo].[GetFilesByMovementMasterID]
    @MovementMasterID BIGINT,
    @TransType VARCHAR(20)
AS
BEGIN
    SELECT FilePath, TransType
    FROM dbo.MOJ_StoreFiles
    WHERE MovementMasterID = @MovementMasterID
      AND TransType = @TransType
    ORDER BY UploadedDate DESC
END
GO
/****** Object:  StoredProcedure [dbo].[GetLastBatchNos]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--ALTER proc [dbo].[GetLastBatchNos]
--as 
--declare @MaxBatchNo bigint


--set @MaxBatchNo=null

--select @MaxBatchNo =  max(BatchNo) from MOJ_Devices

--select case when @MaxBatchNo is null then 101 else @MaxBatchNo + 1  end BatchNo

--union all

--select distinct  BatchNo from dbo.MOJ_Devices order by BatchNo desc

CREATE PROCEDURE [dbo].[GetLastBatchNos]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NextBatchNo BIGINT;

    -- Get the max BatchNo and calculate the next
    SELECT @NextBatchNo = ISNULL(MAX(BatchNo), 100) + 1
    FROM dbo.MOJ_Devices;

    -- Return the next batch number first
    SELECT @NextBatchNo AS BatchNo

    UNION ALL

    -- Then return all existing distinct batch numbers in descending order
    SELECT DISTINCT BatchNo 
    FROM dbo.MOJ_Devices 
    ORDER BY BatchNo DESC;
END


GO
/****** Object:  StoredProcedure [dbo].[GetLastCompDespTransID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


Create proc [dbo].[GetLastCompDespTransID]
 as 


select  CompDisposalID from dbo.MOJ_ComponentDisposal

order by CompDisposalID desc

GO
/****** Object:  StoredProcedure [dbo].[GetLastConsumablesBatchNos]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 

--ALTER proc [dbo].[GetLastConsumablesBatchNos]
--as 
--declare @MaxBatchNo bigint


--set @MaxBatchNo=null

--select @MaxBatchNo =  BatchNo from MOJ_Consumables

--select case when @MaxBatchNo is null then 101 else @MaxBatchNo + 1  end BatchNo

--union all

--select distinct  BatchNo from dbo.MOJ_Consumables order by BatchNo desc


CREATE PROCEDURE [dbo].[GetLastConsumablesBatchNos]
AS
BEGIN
    SET NOCOUNT ON;

    DECLARE @NextBatchNo BIGINT;

    -- Get the max existing batch number and calculate the next
    SELECT @NextBatchNo = ISNULL(MAX(BatchNo), 100) + 1
    FROM dbo.MOJ_Consumables;

    -- Return the next batch number first
    SELECT @NextBatchNo AS BatchNo

    UNION ALL

    -- Then return all existing distinct batch numbers in descending order
    SELECT DISTINCT BatchNo 
    FROM dbo.MOJ_Consumables
    ORDER BY BatchNo DESC;
END

GO
/****** Object:  StoredProcedure [dbo].[GetLastConsumablesTransactionID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create proc [dbo].[GetLastConsumablesTransactionID]
 as 


select IssueMasterID from dbo.MOJ_ConsumableIssueMaster

order by IssueMasterID desc


GO
/****** Object:  StoredProcedure [dbo].[GetLastTransactionID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[GetLastTransactionID]
 as 


select  MovementMasterID from dbo.MOJ_DeviceMovementMaster

order by MovementMasterID desc

GO
/****** Object:  StoredProcedure [dbo].[GetLastUser]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetLastUser]
    @DeviceID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT TOP 1 M.FKEmpID
    FROM MOJ_DeviceMovementDetails D
    INNER JOIN MOJ_DeviceMovementMaster M ON D.FKMovementMasterID = M.MovementMasterID
    WHERE M.FKMovementTypeID = 3 AND D.FKDeviceID = @DeviceID
    ORDER BY M.MovementMasterID DESC;
END;
GO
/****** Object:  StoredProcedure [dbo].[GetManufactures]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROC [dbo].[GetManufactures] 
as 
select  ManID,ManName from dbo.MOJ_Manufactures


GO
/****** Object:  StoredProcedure [dbo].[GetModelList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetModelList]
@DeviceType int=null
as
SELECT     MOJ_Models.ModelID, MOJ_Models.FKManID, MOJ_Manufactures.ManName + ' - ' + MOJ_Models.ModelName AS ModelName, MOJ_DeviceType.TypeName
FROM         MOJ_Models INNER JOIN
                       MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID 
					   WHERE (@DeviceType is null or MOJ_DeviceType.TypeID =@DeviceType )
					  order by MOJ_Manufactures.ManName , MOJ_Models.ModelName
GO
/****** Object:  StoredProcedure [dbo].[GetModelListByManu]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create proc [dbo].[GetModelListByManu]
@ManID int=null
as
SELECT     MOJ_Models.ModelID, MOJ_Models.FKManID, MOJ_Manufactures.ManName + ' - ' + MOJ_Models.ModelName AS ModelName 
FROM         MOJ_Models INNER JOIN
                       MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID 
					   WHERE (@ManID is null or MOJ_Manufactures.ManID =@ManID )
					  order by MOJ_Manufactures.ManName , MOJ_Models.ModelName

GO
/****** Object:  StoredProcedure [dbo].[GetModelListExt]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 

create proc [dbo].[GetModelListExt] 
@DeviceType nvarchar(500)=null
as
SELECT     MOJ_Models.ModelID, MOJ_Models.FKManID, MOJ_Manufactures.ManName + ' - ' + MOJ_Models.ModelName AS ModelName, MOJ_DeviceType.TypeName
FROM         MOJ_Models INNER JOIN
                       MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID 
					   WHERE  (@DeviceType is null or MOJ_DeviceType.TypeID in (select * from dbo.fnSplit(@DeviceType,',')) )
					  order by MOJ_Manufactures.ManName , MOJ_Models.ModelName

GO
/****** Object:  StoredProcedure [dbo].[GetNewDeviceCode]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetNewDeviceCode]
 as 
declare @MaxDeviceID int
declare @DeviceCode nvarchar(50) 

set @MaxDeviceID=null
select @MaxDeviceID=max(DeviceID) from dbo.MOJ_Devices 

--WHERE DeviceCode <>'1003a' and DeviceCode <> 'd'
--SELECT substring(DeviceCode, PatIndex('%[0-9]%', DeviceCode), len(DeviceCode)) DeviceCode  FROM MOJ_Devices 
--SELECT substring(DeviceCode, PatIndex('[0-9]', DeviceCode), len(DeviceCode)) FROM MOJ_Devices 

--select @DeviceCode = DeviceCode from MOJ_Devices where DeviceID=@MaxDeviceID
 SET @DeviceCode = (SELECT MAX(CAST (REPLACE(DeviceCode, 'MOJ', '') AS INT)) DeviceCode  FROM MOJ_Devices)
if (@DeviceCode is null) 
select 1001
else
select   @DeviceCode  + 1


GO
/****** Object:  StoredProcedure [dbo].[GetNewDeviceTag]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
 

Create proc [dbo].[GetNewDeviceTag]
 as 
declare @MaxDeviceID nvarchar(10)
declare @DeviceTag nvarchar(60) 

set @MaxDeviceID=null
select @MaxDeviceID=max(AssetTag) from dbo.MOJ_Devices 

SET @DeviceTag = (SELECT MAX(CAST (REPLACE(AssetTag, 'MOJ', '') AS nvarchar)) AssetTag  FROM MOJ_Devices)
 
if (@DeviceTag is null) 
select 1001
else
select   @DeviceTag  + 1


GO
/****** Object:  StoredProcedure [dbo].[GetOpeningStatus]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetOpeningStatus] 
as 
SELECT   StatusID , StatusName from  dbo.MOJ_Status

GO
/****** Object:  StoredProcedure [dbo].[GetParentModelList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create PROC [dbo].[GetParentModelList] 
as 
select  MOJ_Models.ModelID, MOJ_Manufactures.ManName + ' - ' + MOJ_Models.ModelName AS ParentModel from MOJ_Models INNER JOIN
MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID where ModelID in (select FKParantModelID from MOJ_ConsumableModel)
order by MOJ_Manufactures.ManName 

  



GO
/****** Object:  StoredProcedure [dbo].[GetPOBalanceBySearch]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--USE [MOJStore]
--GO
--/****** Object:  StoredProcedure [dbo].[GetPOBalanceBySearch]    Script Date: 10-Dec-25 12:13:37 PM ******/
--SET ANSI_NULLS ON
--GO
--SET QUOTED_IDENTIFIER ON
--GO
--ALTER PROCEDURE [dbo].[GetPOBalanceBySearch]
--    @SupplierID INT              = NULL,
--    @PONumber NVARCHAR(50)       = NULL,
--    @RequestItemID INT           = NULL,
--    @ExpectedDeliveryDate DATE   = NULL,
--    @Status INT                  = NULL,
--    @PODate DATE                 = NULL,
--	@CategoryID INT              = NULL
--AS
--BEGIN

--SELECT 
--    PO.PONumber,
--    V.VendorName AS SupplierName,

--    /* 🔥 Corrected — if Device pull from MOJ_Models, if Consumable pull from MOJ_ConsumableModel */
--    CASE 
--        WHEN PRI.CategoryID = 1 THEN DM.ModelName
--        WHEN PRI.CategoryID = 2 THEN CM.ModelName
--    END AS ModelName,

--    /* DeviceType only valid for devices, so safe to return null for consumables */
--    DT.TypeName,

--    POI.POItemID,
--    POI.QuantityOrdered,

--    /* Consumables = sum Qty  |  Devices = count */
--    CASE 
--        WHEN PRI.CategoryID = 2 THEN ISNULL(SUM(C.Qty), 0)
--        WHEN PRI.CategoryID = 1 THEN ISNULL(COUNT(DV.DeviceID), 0)
--    END AS DeliveredQty,

--    /* Balance logic */
--    CASE 
--        WHEN PRI.CategoryID = 2 THEN (POI.QuantityOrdered - ISNULL(SUM(C.Qty), 0))
--        WHEN PRI.CategoryID = 1 THEN (POI.QuantityOrdered - ISNULL(COUNT(DV.DeviceID), 0))
--    END AS BalanceQty,

--    PO.ExpectedDeliveryDate,
    
--    PO.PODate

--FROM MOJ_PurchaseOrderItems      POI
--INNER JOIN MOJ_PurchaseOrders    PO  ON POI.FKPOID = PO.POID
--INNER JOIN MOJ_Vendors           V   ON PO.SupplierID = V.VendorID
--INNER JOIN MOJ_PurchaseRequestItems PRI ON POI.FKRequestItemID = PRI.RequestItemID

--/* 🔥 Correct JOIN logic */
--LEFT JOIN MOJ_Models DM 
--    ON PRI.CategoryID = 1 AND PRI.ItemID = DM.ModelID
--LEFT JOIN MOJ_ConsumableModel CM 
--    ON PRI.CategoryID = 2 AND PRI.ItemID = CM.ModelID

--/* For delivered counts */
--LEFT JOIN MOJ_Consumables       C  ON PRI.CategoryID = 2 AND POI.POItemID = C.FKPOItemID
--LEFT JOIN MOJ_Devices           DV ON PRI.CategoryID = 1 AND POI.POItemID = DV.FKPOItemID

--LEFT JOIN MOJ_DeviceType DT  
--    ON  (PRI.CategoryID = 1 AND DM.FKDeviceType = DT.TypeID)
--    OR  (PRI.CategoryID = 2 AND CM.FKDeviceType = DT.TypeID)
--WHERE 
--    (@CategoryID IS NULL OR PRI.CategoryID = @CategoryID) AND
--    (@SupplierID IS NULL OR PO.SupplierID = @SupplierID) AND
--	(@PONumber   IS NULL OR PO.PONumber LIKE '%' + @PONumber + '%') AND
--    (@RequestItemID IS NULL OR POI.FKRequestItemID = @RequestItemID) AND
--    (@ExpectedDeliveryDate IS NULL OR PO.ExpectedDeliveryDate = @ExpectedDeliveryDate) AND
--    (@Status IS NULL OR PO.Status = @Status) AND
--    (@PODate IS NULL OR PO.PODate = @PODate)

--GROUP BY 
--    PO.PONumber, V.VendorName,
--    CASE 
--        WHEN PRI.CategoryID = 1 THEN DM.ModelName
--        WHEN PRI.CategoryID = 2 THEN CM.ModelName
--    END,
--    DT.TypeName,
--    POI.POItemID, POI.QuantityOrdered, 
--    PO.ExpectedDeliveryDate, PO.Status, PO.PODate, PRI.CategoryID

--HAVING 
--    CASE 
--        WHEN PRI.CategoryID = 2 THEN (POI.QuantityOrdered - ISNULL(SUM(C.Qty), 0))
--        WHEN PRI.CategoryID = 1 THEN (POI.QuantityOrdered - ISNULL(COUNT(DV.DeviceID), 0))
--    END > 0

--ORDER BY PO.PONumber, POI.POItemID;

--END
CREATE PROCEDURE [dbo].[GetPOBalanceBySearch]
    @SupplierID INT              = NULL,
    @PONumber NVARCHAR(50)       = NULL,
    @RequestItemID INT           = NULL,
    @ExpectedDeliveryDate DATE   = NULL,
    @Status INT                  = NULL,
    @PODate DATE                 = NULL,
	@CategoryID INT              = NULL
AS
BEGIN

SELECT 
    PO.PONumber,
    V.VendorName AS SupplierName,

    CASE 
        WHEN PRI.CategoryID = 1 THEN DM.ModelName
        WHEN PRI.CategoryID = 2 THEN CM.ModelName
    END AS ModelName,

    DT.TypeName,

    POI.POItemID,
    POI.QuantityOrdered,

    CASE 
        WHEN PRI.CategoryID = 2 THEN ISNULL(SUM(C.Qty), 0)
        WHEN PRI.CategoryID = 1 THEN ISNULL(COUNT(DV.DeviceID), 0)
    END AS DeliveredQty,

    CASE 
        WHEN PRI.CategoryID = 2 THEN (POI.QuantityOrdered - ISNULL(SUM(C.Qty), 0))
        WHEN PRI.CategoryID = 1 THEN (POI.QuantityOrdered - ISNULL(COUNT(DV.DeviceID), 0))
    END AS BalanceQty,

    PO.ExpectedDeliveryDate,
    PO.PODate

FROM MOJ_PurchaseOrderItems      POI
INNER JOIN MOJ_PurchaseOrders    PO  ON POI.FKPOID = PO.POID
INNER JOIN MOJ_Vendors           V   ON PO.SupplierID = V.VendorID
INNER JOIN MOJ_PurchaseRequestItems PRI ON POI.FKRequestItemID = PRI.RequestItemID

LEFT JOIN MOJ_Models DM 
    ON PRI.CategoryID = 1 AND PRI.ItemID = DM.ModelID
LEFT JOIN MOJ_ConsumableModel CM 
    ON PRI.CategoryID = 2 AND PRI.ItemID = CM.ModelID

LEFT JOIN MOJ_Consumables       C  ON PRI.CategoryID = 2 AND POI.POItemID = C.FKPOItemID
LEFT JOIN MOJ_Devices           DV ON PRI.CategoryID = 1 AND POI.POItemID = DV.FKPOItemID

LEFT JOIN MOJ_DeviceType DT  
    ON  (PRI.CategoryID = 1 AND DM.FKDeviceType = DT.TypeID)
    OR  (PRI.CategoryID = 2 AND CM.FKDeviceType = DT.TypeID)

WHERE 
    (@CategoryID IS NULL OR PRI.CategoryID = @CategoryID) AND
    (@SupplierID IS NULL OR PO.SupplierID = @SupplierID) AND
	(@PONumber   IS NULL OR PO.PONumber LIKE '%' + @PONumber + '%') AND
    (@RequestItemID IS NULL OR POI.FKRequestItemID = @RequestItemID) AND
    (@ExpectedDeliveryDate IS NULL OR PO.ExpectedDeliveryDate = @ExpectedDeliveryDate) AND
    (@Status IS NULL OR PO.Status = @Status) AND
    (@PODate IS NULL OR PO.PODate = @PODate)

GROUP BY 
    PO.PONumber, V.VendorName,
    CASE 
        WHEN PRI.CategoryID = 1 THEN DM.ModelName
        WHEN PRI.CategoryID = 2 THEN CM.ModelName
    END,
    DT.TypeName,
    POI.POItemID, POI.QuantityOrdered, 
    PO.ExpectedDeliveryDate, PO.Status, PO.PODate, PRI.CategoryID

ORDER BY PO.PONumber, POI.POItemID;

END
GO
/****** Object:  StoredProcedure [dbo].[GetPOConsBalanceByPOItemID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create  PROCEDURE [dbo].[GetPOConsBalanceByPOItemID]
    @POItemID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        --b.POItemID,
        --c.ItemID,
        --b.QuantityOrdered,
        --ISNULL(d.Deliv, 0) AS Delivered,
        (b.QuantityOrdered - ISNULL(d.Deliv, 0)) AS BalanceQty
    FROM 
        MOJ_PurchaseOrderItems b
    INNER JOIN 
        MOJ_PurchaseRequestItems c ON b.FKRequestItemID = c.RequestItemID AND c.CategoryID = 2
    LEFT JOIN 
        (SELECT FKPOItemID, SUM(Qty) AS Deliv 
         FROM MOJ_Consumables 
         GROUP BY FKPOItemID) d ON b.POItemID = d.FKPOItemID
    WHERE 
        b.POItemID = @POItemID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPODetailsByPOID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetPODetailsByPOID]
    @POID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
    ROW_NUMBER() OVER (ORDER BY poi.POItemID) AS [No],
   
    CASE pri.CategoryID 
        WHEN 1 THEN 'Device'
        WHEN 2 THEN 'Consumable'
        ELSE 'Unknown'
    END AS Category,
    ISNULL(dm.ModelName, cm.ModelName) AS ItemName,
    poi.QuantityOrdered
FROM MOJ_PurchaseOrderItems poi
INNER JOIN MOJ_PurchaseRequestItems pri ON poi.FKRequestItemID = pri.RequestItemID
LEFT JOIN MOJ_Models dm ON pri.CategoryID = 1 AND pri.ItemID = dm.ModelID
LEFT JOIN MOJ_ConsumableModel cm ON pri.CategoryID = 2 AND pri.ItemID = cm.ModelID
WHERE poi.FKPOID = @POID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPOHeaderByID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetPOHeaderByID]
    @POID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT POID, FKRequestID, SupplierID, PONumber, PODate, ExpectedDeliveryDate, Status, TotalAmount, Remarks
    FROM MOJ_PurchaseOrders
    WHERE POID = @POID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPOIds]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetPOIds]
AS
BEGIN
    SET NOCOUNT ON;
	
    SELECT POID
    FROM dbo.MOJ_PurchaseOrders
    ORDER BY POID DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[GetPOItemBatchDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetPOItemBatchDetails]
    @POItemID INT
AS
BEGIN

SELECT 
    C.BatchNo,
    CONVERT(VARCHAR(10), C.EntryDate, 105) AS DeliveryDate,  -- dd-mm-yyyy
    C.Qty,
    DATEDIFF(DAY, PO.ExpectedDeliveryDate, C.EntryDate) AS DelayDays,
    (DATEDIFF(DAY, PO.ExpectedDeliveryDate, C.EntryDate) / 7) AS DelayWeeks
FROM 
    MOJ_Consumables C
INNER JOIN MOJ_PurchaseOrderItems POI ON C.FKPOItemID = POI.POItemID
INNER JOIN MOJ_PurchaseOrders PO      ON POI.FKPOID = PO.POID
WHERE 
    C.FKPOItemID = @POItemID
ORDER BY 
    C.EntryDate DESC

END
GO
/****** Object:  StoredProcedure [dbo].[GetPOItemIDByPONumberAndItemID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create  PROCEDURE [dbo].[GetPOItemIDByPONumberAndItemID]
    @PONumber NVARCHAR(20),
    @ItemID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        poi.POItemID
    FROM 
        MOJ_PurchaseOrders po
        INNER JOIN MOJ_PurchaseOrderItems poi ON po.POID = poi.FKPOID
        INNER JOIN MOJ_PurchaseRequestItems pri ON poi.FKRequestItemID = pri.RequestItemID
    WHERE 
        po.PONumber = @PONumber
        AND pri.ItemID = @ItemID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPONumbers]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetPONumbers]
    @Filter BIT = 0   -- 0 = all, 1 = exclude Delivered All & Completed Project
AS
BEGIN
    SET NOCOUNT ON;

    SELECT PONumber, POID
    FROM dbo.MOJ_PurchaseOrders
    WHERE (
        @Filter = 0
        OR (Status NOT IN ('Delivered All', 'Completed Project'))
    )
    ORDER BY POID DESC;
END
GO
/****** Object:  StoredProcedure [dbo].[GetPRDetailsByRequestID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[GetPRDetailsByRequestID]
    @RequestID INT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT 
        pri.RequestItemID,                               -- ✅ include primary key for update/delete
        ROW_NUMBER() OVER (ORDER BY pri.RequestItemID) AS [No],
        pri.CategoryID,
        pri.ItemID,
        CASE pri.CategoryID 
            WHEN 1 THEN 'Devices' 
            WHEN 2 THEN 'Consumables' 
            ELSE 'Unknown' 
        END AS [Type Name],
        ISNULL(m.ModelName, cm.ModelName) AS [Item Name],
        pri.RequestedQty AS [RequestedQty],              -- ✅ rename to match your VB column
        pri.Price AS Price
    FROM MOJ_PurchaseRequestItems pri
    LEFT JOIN MOJ_Models m ON pri.CategoryID = 1 AND pri.ItemID = m.ModelID
    LEFT JOIN MOJ_ConsumableModel cm ON pri.CategoryID = 2 AND pri.ItemID = cm.ModelID
    WHERE pri.FKRequestID = @RequestID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPRHeaderByID]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetPRHeaderByID]
    @RequestID INT
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT  RequestID, RequestNo, RequestDate, RequestedBy, Purpose, Dept, Note
    FROM MOJ_PurchaseRequests
    WHERE  RequestID = @RequestID
END
GO
/****** Object:  StoredProcedure [dbo].[GetPRItems]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create PROCEDURE [dbo].[GetPRItems]
    @Keyword INT
AS
BEGIN
    SET NOCOUNT ON;

SELECT 
    ROW_NUMBER() OVER (ORDER BY pri.RequestItemID) AS [No],
    CASE pri.CategoryID 
        WHEN 1 THEN 'Devices' 
        WHEN 2 THEN 'Consumables' 
        ELSE 'Unknown' 
    END AS [Type Name],
    ISNULL(m.ModelName, cm.ModelName) AS [Item Name],
    pri.RequestedQty AS [Quantity],
    pri.Price AS [Price],
    pri.RequestItemID
FROM MOJ_PurchaseRequestItems pri
LEFT JOIN MOJ_Models m ON pri.CategoryID = 1 AND pri.ItemID = m.ModelID
LEFT JOIN MOJ_ConsumableModel cm ON pri.CategoryID = 2 AND pri.ItemID = cm.ModelID
WHERE pri.FKRequestID = @Keyword
  AND pri.RequestItemID NOT IN (
      SELECT FKRequestItemID FROM MOJ_PurchaseOrderItems
  )
END
GO
/****** Object:  StoredProcedure [dbo].[GetPurchaseDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[GetPurchaseDetails]
@BatchNo bigint
as

SELECT        dbo.MOJ_Devices.DeviceName, dbo.MOJ_Devices.SerialNumber, dbo.MOJ_Devices.DeviceCode,dbo.MOJ_Devices.AssetTag,MOJ_Devices.WarrantyEndDate,dbo.MOJ_Devices.EntryDate,
						dbo.MOJ_PurchaseMaster.BatchNo,dbo.MOJ_PurchaseMaster.PurchaseDate,dbo.MOJ_PurchaseMaster.DeliveryNote, dbo.MOJ_PurchaseMaster.WarrantyPeriod, dbo.MOJ_PurchaseMaster.Remarks,dbo.MOJ_PurchaseMaster.PONumber,  
                         MOJ_Stores.StoreName,MOJ_Conditions.ConditionName,StaffName,MOJ_Vendors.VendorName
FROM            dbo.MOJ_Devices INNER JOIN
                         dbo.MOJ_Models ON dbo.MOJ_Devices.FKModelID = dbo.MOJ_Models.ModelID INNER JOIN
						 MOJ_Stores on MOJ_Devices.FKStoreID=MOJ_Stores.StoreID INNER JOIN
						 MOJ_Conditions on MOJ_Devices.FKConditionID=MOJ_Conditions.ConditionID INNER JOIN
						 MOJ_Staffs on MOJ_Devices.FKUpdatedBy=MOJ_Staffs.StaffID INNER JOIN
						
                         dbo.MOJ_PurchaseMaster ON dbo.MOJ_Devices.BatchNo = dbo.MOJ_PurchaseMaster.BatchNo left JOIN
						  MOJ_Vendors on MOJ_PurchaseMaster.FKVendorID=MOJ_Vendors.VendorID
						  where @BatchNo=dbo.MOJ_PurchaseMaster.BatchNo
GO
/****** Object:  StoredProcedure [dbo].[GetPurpose]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create proc [dbo].[GetPurpose] 
as 
 select PurposeID,PurposeName  from dbo.MOJ_TransactionPurpose
GO
/****** Object:  StoredProcedure [dbo].[GetRegisteredEmployee]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create proc [dbo].[GetRegisteredEmployee] 

@Keyword as nvarchar(100)
as
select EmpID from dbo.MOJ_Devices
left join MOJ_Employees M on m.EmpID=MOJ_Devices.FKEmpID
where SerialNumber=@Keyword or DeviceCode=@Keyword or AssetTag=@Keyword
GO
/****** Object:  StoredProcedure [dbo].[GetRequestItems]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GetRequestItems]
    @RequestID BIGINT
AS
BEGIN
    SELECT 
        RI.RequestItemID,
        RI.CategoryID,
        RI.ItemID,
        		        -- Device Type Name
        CASE 
            WHEN RI.CategoryID = 1 THEN DT.TypeName
            WHEN RI.CategoryID = 2 THEN CT.TypeName
            ELSE 'Unknown'
        END AS TypeName,

		   -- Manufacturer Name
        CASE 
            WHEN RI.CategoryID = 1 THEN MF.ManName
            WHEN RI.CategoryID = 2 THEN CMF.ManName
            ELSE 'Unknown'
        END AS ManName,

        -- Item Name
        CASE 
            WHEN RI.CategoryID = 1 THEN M.ModelName
            WHEN RI.CategoryID = 2 THEN C.ModelName
            ELSE 'Unknown'
        END AS ItemName,
		RI.RequestedQty
		

     

    FROM 
        MOJ_PurchaseRequestItems RI
    INNER JOIN 
        MOJ_PurchaseRequests PR ON PR.RequestID = RI.FKRequestID

    -- Device category joins (CategoryID = 1)
    LEFT JOIN 
        MOJ_Models M ON RI.CategoryID = 1 AND RI.ItemID = M.ModelID
    LEFT JOIN 
        MOJ_DeviceType DT ON M.FKDeviceType = DT.TypeID
    LEFT JOIN 
        MOJ_Manufactures MF ON M.FKManID = MF.ManID

    -- Consumable category joins (CategoryID = 2)
    LEFT JOIN 
        MOJ_ConsumableModel C ON RI.CategoryID = 2 AND RI.ItemID = C.ModelID
    LEFT JOIN 
        MOJ_DeviceType CT ON C.FKDeviceType = CT.TypeID
    LEFT JOIN 
        MOJ_Manufactures CMF ON C.FKManID = CMF.ManID

    WHERE 
        RI.FKRequestID = @RequestID
END
GO
/****** Object:  StoredProcedure [dbo].[GetStaffList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetStaffList] 
as 
select StaffID,StaffName from dbo.MOJ_Staffs where Status=1



GO
/****** Object:  StoredProcedure [dbo].[GetStatusList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetStatusList] 
as 
select StatusID,StatusName  from dbo.MOJ_Status



GO
/****** Object:  StoredProcedure [dbo].[GetStores]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetStores] 
as 
SELECT     MOJ_Stores.StoreID, MOJ_Stores.FKBuildingID, MOJ_Buildings.BuildingName + ' - ' + MOJ_Stores.StoreName as StoreName FROM MOJ_Stores INNER JOIN
                      MOJ_Buildings ON MOJ_Stores.FKBuildingID = MOJ_Buildings.BuildingID

GO
/****** Object:  StoredProcedure [dbo].[GetSubjects]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[GetSubjects]
 
@StaffID int,
@Keyword nvarchar(50)
 as

SELECT * 
    FROM MOJ_FollowUp
    WHERE (Subject LIKE '%' + @Keyword + '%' OR @Keyword = '')
    AND FKStaffID = @StaffID order by FollowUpID asc


GO
/****** Object:  StoredProcedure [dbo].[GetTerminatedList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create proc [dbo].[GetTerminatedList]

@yearid int=2021,@monthId int=5
AS
SELECT [FileNumber]
      ,[FullNameEn]
      ,[FullNameAr]
       ,[EndDate]
	
  FROM [TMS].[dbo].[Employees] where MONTH (EndDate )=@monthId and YEAR (EndDate ) =@yearid 
 
  order by EndDate asc
GO
/****** Object:  StoredProcedure [dbo].[GetTonerStock]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[GetTonerStock]
as
select  FKStoreID ,  ItemName+'-'+ d.ModelName , sum (Qty ) -ISNULL( 
(select sum  (b.IssuedQty ) from MOJ_ConsumableIssueMaster a inner join MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID


 where a.FKStoreID =c.FKStoreID and  b.FKModelID = c.FKModelID  group by FKModelID , FKStoreID),0) Qty
 from MOJ_Consumables C
inner join MOJ_ConsumableModel m on c.FKModelID =m.ModelID  inner join MOJ_Models d on m.FKParantModelID =d.ModelID 

 group by FKModelID , FKStoreID , ItemName ,d.ModelName
order by sum (Qty ) -ISNULL( (select sum  (b.IssuedQty ) from MOJ_ConsumableIssueMaster a inner join MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID where a.FKStoreID =c.FKStoreID and  b.FKModelID = c.FKModelID  group by FKModelID , FKStoreID),0) 


GO
/****** Object:  StoredProcedure [dbo].[GetTransactionByDevice]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--exec GetTransactionByDevice '20171111' ,320,12822

CREATE proc[dbo].[GetTransactionByDevice]
@TransDate datetime,
@FKEmpID int,
@FKDeviceID int
AS
SELECT     MM.MovementMasterID FROM MOJ_DeviceMovementMaster AS MM  inner join
					MOJ_DeviceMovementDetails as MD on mm.MovementMasterID=md.FKMovementMasterID
					                       
WHERE   (mm.FKMovementTypeID = 1 and cast(MM.MovementDate as date)  = @TransDate and mm.FKEmpID=@FKEmpID and md.FKDeviceID=@FKDeviceID)

order by MM.MovementDate asc
GO
/****** Object:  StoredProcedure [dbo].[GetTransactionHistoryByDate]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--exec GetTransactionHistoryByDate null, '20190328' ,'20190328'

CREATE proc  [dbo].[GetTransactionHistoryByDate]
@TranType  int = 0,
@FromDate datetime=null,
@ToDate datetime=null
AS
SELECT     MM.MovementMasterID, MM.TicketNo,mm.MovementDate, B.BuildingName, 
		S.StaffName, S.JobNumber, MT.MovementTypeName, MM.Remarks

FROM         MOJ_DeviceMovementMaster AS MM INNER JOIN
                     
                      MOJ_MovementTypes AS MT ON MM.FKMovementTypeID = MT.MovementTypeID INNER JOIN
                      MOJ_Staffs AS S ON MM.FKStaffID = S.StaffID INNER JOIN
                      MOJ_Buildings AS B ON MM.FKBuildingID = B.BuildingID
WHERE   (mm.FKMovementTypeID = @TranType or @TranType =0) 
and (@FromDate is null or cast(MM.MovementDate as date) > = @FromDate) and (@ToDate is null or cast(MM.MovementDate as date) < = @ToDate)


--FORMAT(ISNULL(DeviceTranc.MovementDate, MOJ_Devices.EntryDate), 'dd-MM-yyyy') AS LastIssueDate
--MM.MovementDate is null or MM.MovementDate > = @FromDate and  MM.MovementDate is null or MM.MovementDate  < = @ToDate
and (@FromDate is null or cast(MM.MovementDate as date) > = @FromDate) and (@ToDate is null or cast(MM.MovementDate as date) < = @ToDate)
order by MM.MovementDate asc

GO
/****** Object:  StoredProcedure [dbo].[GetTransactionType]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetTransactionType] 
as 
select  MovementTypeID,MovementTypeName from dbo.MOJ_MovementTypes 



GO
/****** Object:  StoredProcedure [dbo].[GettRequestIDs]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[GettRequestIDs]
AS
BEGIN
    SET NOCOUNT ON;
	
    SELECT RequestID
    FROM dbo.MOJ_PurchaseRequests
    ORDER BY RequestID DESC;
END











--AS
--BEGIN
--    SET NOCOUNT ON;

--    DECLARE @NextRequestID BIGINT;

--    -- Calculate the next RequestID (for display)
--    SELECT @NextRequestID = ISNULL(MAX(RequestID), 1000) + 1
--    FROM dbo.MOJ_PurchaseRequests;

--    -- Return the next RequestID first
--    SELECT @NextRequestID AS RequestID

--    UNION ALL

--    -- Return all existing RequestIDs in descending order
--    SELECT RequestID
--    FROM dbo.MOJ_PurchaseRequests
--    ORDER BY RequestID DESC;
--END
GO
/****** Object:  StoredProcedure [dbo].[GetTypeList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[GetTypeList]
as
SELECT TypeID,TypeName from dbo.MOJ_DeviceType   where IsConsumable=0 order by TypeName asc


GO
/****** Object:  StoredProcedure [dbo].[InsertBranch]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[InsertBranch]
			
           
		   @BuildingName nvarchar(100),
           @Location nvarchar(100)
		   
			
as
INSERT INTO [dbo].[MOJ_Buildings]
		 ( [BuildingName],
           [Location])
           
     VALUES
           (@BuildingName ,@Location)

GO
/****** Object:  StoredProcedure [dbo].[InsertComponentsDesposal]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
	Create PROCEDURE [dbo].[InsertComponentsDesposal]
    @DeviceID INT,
    @LastUserID INT = NULL,      -- Optional, defaults to NULL
    @StaffID INT = NULL,         -- Optional, defaults to NULL
    @CompSerialNo NVARCHAR(50),
    @CompType NVARCHAR(50),
    @CompStatus NVARCHAR(50),
    @BackupStatus NVARCHAR(50),
    @DisposalDate DATE = NULL,   -- Optional, defaults to GETDATE()
    @Notes NVARCHAR(500) = NULL -- Optional, defaults to NULL
AS
 

 
    
    -- Insert into the MOJ_ComponentDisposal table
    INSERT INTO MOJ_ComponentDisposal (
        DeviceID, LastUserID, StaffID, CompSerialNo, CompType, CompStatus, BackupStatus, DisposalDate, Notes
    )
    VALUES (@DeviceID, @LastUserID, @StaffID, @CompSerialNo, @CompType, @CompStatus, @BackupStatus, @DisposalDate, @Notes)
 
GO
/****** Object:  StoredProcedure [dbo].[InsertConsumables]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertConsumables]
		   @ItemName nvarchar(100),
           @FKModelID int,
           @Qty int,
           @FKStoreID int,
           @Remarks nvarchar(max),
           @FKUpdatedBy int,
           @FKConditionID int,
           @EntryDate datetime,
           @BatchNo bigint,
           @InvoiceNo nvarchar(100),
           @Verified bit,
           @Description nvarchar(max),
           @FKVendorID int,
           @ManYear int,
           @EOL datetime,
           @WarrantyExpiry datetime,
		   @FKPOItemID as int=null,
		   @PONumber as nvarchar(50),
           @Rack as nvarchar(50)
  		   	
as
IF (@FKPOItemID = 0)
     set @FKPOItemID=null 

INSERT INTO [dbo].[MOJ_Consumables]
           ([ItemName]
           ,[FKModelID]
           ,[Qty]
           ,[FKStoreID]
           ,[Remarks]
           ,[FKUpdatedBy]
           ,[FKConditionID]
           ,[EntryDate]
           ,[BatchNo]
           ,[InvoiceNo]
           ,[Verified]
           ,[Description]
           ,[FKVendorID]
           ,[ManYear]
           ,[EOL]
           ,[WarrantyExpiry]
		   ,[FKPOItemID]
		   ,[PONumber]
           ,[Rack])
     VALUES
           (@ItemName,
           @FKModelID,
           @Qty,
           @FKStoreID,
           @Remarks,
           @FKUpdatedBy,
           @FKConditionID,
           @EntryDate,
           @BatchNo,
           @InvoiceNo,
           @Verified,
           @Description,
           @FKVendorID,
           @ManYear,
           @EOL,
           @WarrantyExpiry,
		   @FKPOItemID,
		   @PONumber,
           @Rack)
GO
/****** Object:  StoredProcedure [dbo].[InsertConsumablesModels]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create proc [dbo].[InsertConsumablesModels]
			
           @FKManID int,
		   @FKParantModelID int,
		   @ModelName nvarchar(100),
           @FKDeviceType int,		
		   @description nvarchar(200)=null
		
as
INSERT INTO [MOJ_ConsumableModel]
           ([FKManID]
		   ,[FKParantModelID]
           ,[ModelName]
           ,[FKDeviceType]
		   ,[description])

     
	 VALUES
           (@FKManID,@FKParantModelID,@ModelName,@FKDeviceType,@description)


GO
/****** Object:  StoredProcedure [dbo].[InsertConsumablesTransactionDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[InsertConsumablesTransactionDetails]
@FKIssueMasterID bigint,
@FKModelID int,
@Qty int
AS
INSERT INTO [MOJ_ConsumableIssueDetails]
           ([FKIssueMasterID]
           ,[FKModelID]
		   ,[IssuedQty])
     VALUES
           (@FKIssueMasterID, 
			@FKModelID,
			@Qty)

GO
/****** Object:  StoredProcedure [dbo].[InsertConsumableTransactionDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create proc [dbo].[InsertConsumableTransactionDetails]
@IssueMasterID bigint,
@FKModelID int,
@IssuedQty int
AS
INSERT INTO [MOJ_ConsumableIssueDetails]
           ([FKIssueMasterID]
		   ,[FKModelID]
           ,[IssuedQty])
     VALUES
           (@IssueMasterID, 
			@FKModelID,
			@IssuedQty)


GO
/****** Object:  StoredProcedure [dbo].[InsertConsumableTransactionMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



create proc [dbo].[InsertConsumableTransactionMaster]
@FKMovementTypeID int,
           @TicketNo nvarchar(100),
           @FKUpdatedBy int,
           @FKStaffID int,
           @IssueDate datetime,
           @FKBuildingID int,
           @Remarks nvarchar(max),
           @FKStoreID int=null,
		   @MasterID bigint out,
		   @FKEmpID int = null
AS
INSERT INTO [MOJ_ConsumableIssueMaster]
   
           ([TicketNo]
           ,[FKUpdatedBy]
           ,[FKStaffID]
           ,[IssueDate]
           ,[FKBuildingID]
           ,[Remarks]
           ,[FKStoreID]
		   ,[FKEmpID])
		    
     VALUES
          
           (@TicketNo ,
           @FKUpdatedBy ,
           @FKStaffID ,
           @IssueDate ,
           @FKBuildingID ,
           @Remarks ,
           @FKStoreID,
		   @FKEmpID )

Set @MasterID = @@IDENTITY


GO
/****** Object:  StoredProcedure [dbo].[InsertDevices]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[InsertDevices]
			@DeviceName nvarchar(100),
           @DeviceCode nvarchar(100),
           @FKModelID int,
           @SerialNumber nvarchar(500),
           @FKStoreID int,
           @FKStatusID int,
           @Remarks nvarchar(max),
           @FKUpdatedBy int,
           @FKConditionID int,
           @EntryDate datetime,
			@BatchNo bigint,
			@AssetTag nvarchar(100)=null,
			@WarrantyEndDate date,
			@FKPOItemID int
					   			
as
IF (@AssetTag = ''   )
     set @AssetTag=null 
IF (@FKPOItemID = 0   )
     set @FKPOItemID=null 
INSERT INTO [MOJ_Devices]
           ([DeviceName]
           ,[DeviceCode]
           ,[FKModelID]
           ,[SerialNumber]
           ,[FKStoreID]
           ,[FKStatusID]
           ,[Remarks]
           ,[FKUpdatedBy]
           ,[FKConditionID]
           ,[EntryDate]
			,[BatchNo]
			,[AssetTag]
			,[WarrantyEndDate]
			,[Verified]
			,[FKPOItemID])
     VALUES
           (@DeviceName ,
           @DeviceCode ,
           @FKModelID,
           @SerialNumber,
           @FKStoreID, 
           @FKStatusID,
           @Remarks, 
           @FKUpdatedBy,
           @FKConditionID, 
           @EntryDate,
			@BatchNo,
			@AssetTag,
			@WarrantyEndDate,
			1,
			@FKPOItemID)
 


GO
/****** Object:  StoredProcedure [dbo].[InsertEmploye]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertEmploye]
			
@EmpNameAr nvarchar(200),
@EmpNameEng nvarchar(200),
@IdNo nvarchar(100),
@JobNo nvarchar(50),
@JobTitle nvarchar(100),
@Dept nvarchar(100),
@Section nvarchar(100),
@Location nvarchar(100),
@FloorNo nvarchar(100),
@RoomNo nvarchar(100),
@TelNo nvarchar(100),
@Note nvarchar(200),
@MobileNo nvarchar(200),
@Email nvarchar(200),
@EmpStatus nvarchar(200),
@FKCatId int
		
			
as
INSERT INTO [dbo].[MOJ_Employees]
		   ([EmpNameAr],
			[EmpNameEng],
			[IdNo],
			[JobNo],
			[JobTitle],
			[Dept],
			[Section],
			[Location],
			[FloorNo],
			[RoomNo],
			[TelNo],
			[Note],
			[MobileNo],
			[Email],
			[EmpStatus],
			[FKCatId])



     VALUES
           
		   (@EmpNameAr,@EmpNameEng,@IdNo,@JobNo,@JobTitle,@Dept,@Section,@Location,@FloorNo,@RoomNo,@TelNo,@Note,@MobileNo,@Email,@EmpStatus,@FKCatId)



GO
/****** Object:  StoredProcedure [dbo].[InsertEmpWatchList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[InsertEmpWatchList]
				    @EmpID int,
					@StaffID int,
					@ListNo nvarchar(100)
AS

INSERT INTO [MOJ_EmpWatchList]
           ([EmpID]
		   ,[StaffID]
		   ,[ListNo])

VALUES
           (@EmpID,
			@StaffID,
			@ListNo)

GO
/****** Object:  StoredProcedure [dbo].[InsertFiles]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertFiles]
    @MovementMasterID BIGINT,
    @BatchNo BIGINT,
    @FileName NVARCHAR(200),
    @FilePath NVARCHAR(500),
    @FileType NVARCHAR(20),
    @UploadedBy INT,
    @TransType VARCHAR(20)     -- new
AS
BEGIN
    INSERT INTO dbo.MOJ_StoreFiles
    (MovementMasterID, BatchNo, FileName, FilePath, FileType, UploadedBy, TransType)
    VALUES (@MovementMasterID, @BatchNo, @FileName, @FilePath, @FileType, @UploadedBy, @TransType)
END
GO
/****** Object:  StoredProcedure [dbo].[InsertManu]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE proc [dbo].[InsertManu]		
           
		   @ManName nvarchar(100)
           
			
as

INSERT INTO  [dbo].[MOJ_Manufactures]
		 ( [ManName])

     VALUES
           (@ManName)

GO
/****** Object:  StoredProcedure [dbo].[InsertModels]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[InsertModels]
			
           @FKManID int,
		   @ModelName nvarchar(100),
           @FKDeviceType int,
		 @ManYear int=null,
		 @description nvarchar(200)=null,
		 @Price nvarchar(50)=null ,
		 @SW1 nvarchar(100)=null,
		 @SW2 nvarchar(100)=null
as
INSERT INTO [MOJ_Models]
           ([FKManID]
           ,[ModelName]
           ,[FKDeviceType]
		   ,[ManYear]
		  
		   ,[description]
		   ,[Price]
		   ,[SW1]
		   ,[SW2])

     
	 VALUES
           (@FKManID,@ModelName,@FKDeviceType,@ManYear,@description,@Price,@SW1,@SW2)

GO
/****** Object:  StoredProcedure [dbo].[InsertPRDetail]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[InsertPRDetail]
    @FKRequestID BIGINT,
    @CategoryID INT,
    @ItemID INT,
    @RequestedQty INT,
    @Price DECIMAL(18,0)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO MOJ_PurchaseRequestItems (FKRequestID, CategoryID, ItemID, RequestedQty, Price)
    VALUES (@FKRequestID, @CategoryID, @ItemID, @RequestedQty, @Price);
END
GO
/****** Object:  StoredProcedure [dbo].[InsertPurchaseMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertPurchaseMaster]
           
	@BatchNo bigint  NULL,
	@FKUpdatedBy int NULL,
	@PurchaseDate datetime NULL,
	@FKStoreID int NULL,
	@FKVendorID int NULL,
	@DeliveryNote nvarchar(50) NULL,
	@WarrantyPeriod int NULL,
	@Remarks nvarchar(max) NULL,
	@PONumber nvarchar(50)
	
AS
INSERT INTO [MOJ_PurchaseMaster]

	([BatchNo]
      ,[FKUpdatedBy]
      ,[PurchaseDate]
      ,[FKStoreID]
      ,[FKVendorID]
      ,[DeliveryNote]
      ,[WarrantyPeriod]
      ,[Remarks]
	  ,[PONumber]) 
		    
     VALUES
        

	  (@BatchNo,
      @FKUpdatedBy,
      @PurchaseDate,
      @FKStoreID,
      @FKVendorID,
      @DeliveryNote,
      @WarrantyPeriod,
      @Remarks,
	  @PONumber)



GO
/****** Object:  StoredProcedure [dbo].[InsertPurchaseOrder]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertPurchaseOrder]
    @FKRequestID int,
    @SupplierID int,
    @PODate date,
    @PONumber nvarchar(50),
    @ExpectedDeliveryDate date,
    @Status nvarchar(50),
    @TotalAmount decimal(12,2),
    @Remarks nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;

    INSERT INTO MOJ_PurchaseOrders (       
        FKRequestID,
        SupplierID,
        PODate,
        PONumber,
        ExpectedDeliveryDate,
        Status,
        TotalAmount,
        Remarks
    )
    VALUES (      
        @FKRequestID,
        @SupplierID,
        @PODate,
        @PONumber,
        @ExpectedDeliveryDate,
        @Status,
        @TotalAmount,
        @Remarks
    );

    SELECT SCOPE_IDENTITY() AS POID; -- ✅ Return newly inserted ID
END
GO
/****** Object:  StoredProcedure [dbo].[InsertPurchaseOrderItem]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- MOJ_InsertPurchaseOrderItem (Updated)
CREATE   PROCEDURE [dbo].[InsertPurchaseOrderItem]
    @FKPOID int,
    @FKRequestItemID int,
    @QuantityOrdered int,
    @Remarks nvarchar(50) = NULL
AS

    
    INSERT INTO MOJ_PurchaseOrderItems ( FKPOID,FKRequestItemID, QuantityOrdered,Remarks)
    VALUES ( @FKPOID,@FKRequestItemID, @QuantityOrdered, @Remarks)

GO
/****** Object:  StoredProcedure [dbo].[InsertPurchaseRequest]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertPurchaseRequest]
    @RequestNo nvarchar(20) = NULL,
    @RequestDate DATE,
    @RequestedBy INT = NULL,
    @Purpose NVARCHAR(50) = NULL,
    @Dept  NVARCHAR(200) = NULL,
    @Note NVARCHAR(100) = NULL
AS

    INSERT INTO [dbo].[MOJ_PurchaseRequests] (
        [RequestNo],
        [RequestDate],
        [RequestedBy],
        [Purpose],
        [Dept],
        [Note]
    )
    VALUES (
        @RequestNo,
        @RequestDate,
        @RequestedBy,
        @Purpose,
        @Dept,
        @Note)

		 SELECT SCOPE_IDENTITY() AS NewID;
GO
/****** Object:  StoredProcedure [dbo].[InsertPurchaseRequestItem]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[InsertPurchaseRequestItem]
    @FKRequestID BIGINT,
    @CategoryID BIGINT,
    @ItemID BIGINT,
    @RequestedQty INT,
	@Price decimal
AS

    INSERT INTO [dbo].[MOJ_PurchaseRequestItems]
           ([FKRequestID], [CategoryID], [ItemID], [RequestedQty],[Price])
    VALUES
           (@FKRequestID, @CategoryID, @ItemID, @RequestedQty,@Price)

GO
/****** Object:  StoredProcedure [dbo].[InsertStaff]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertStaff]
			
           
		   @StaffName nvarchar(100),
           @JobNumber nvarchar(100),
		   @Pasword nvarchar(100),
		   @Rights nvarchar(100)
			
as
INSERT INTO [dbo].[MOJ_Staffs]
		 ( [StaffName],
           [JobNumber],
           [Password],
		   [Rights])
     VALUES
           (@StaffName ,@JobNumber,@Pasword,@Rights)

GO
/****** Object:  StoredProcedure [dbo].[InsertStock]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[InsertStock]
		   @JobNo nvarchar(100),
           @EmpName nvarchar(100),
           @FloorNo nvarchar(100),
           @RoomNo nvarchar(100),
           @FkModelID int,
           @SerialNo nvarchar(100),
		   @AssetTag nvarchar(50),
           @StockDate datetime,
           @TelNo nvarchar(100),
           @Remark nvarchar(max)
AS
INSERT INTO [MOJ_Inventory]
           ([JobNo]
           ,[EmpName]
           ,[FloorNo]
           ,[RoomNo]
           ,[FkModelID]
           ,[SerialNo]
           ,[StockDate]
           ,[TelNo]
           ,[Remark]
		   ,[AssetTag])
     VALUES
           (@JobNo ,
           @EmpName ,
           @FloorNo ,
           @RoomNo ,
           @FkModelID ,
           @SerialNo ,
           @StockDate ,
           @TelNo ,
           @Remark,
		   @AssetTag)

GO
/****** Object:  StoredProcedure [dbo].[InsertStore]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertStore]		
           
		   @StoreName nvarchar(100),
           @FKBuildingID int
			
as

INSERT INTO  [dbo].[MOJ_Stores]
		 ( [FKBuildingID],[StoreName])
		 
     VALUES
           (@FKBuildingID ,@StoreName)

GO
/****** Object:  StoredProcedure [dbo].[InsertSubjects]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[InsertSubjects]
  
    @FKStaffID int,
    @Subject nvarchar(100),
    @SubType nvarchar(50)= NULL,
    @Priority nvarchar(50)= NULL,
    @StartDate date= NULL,
    @DueDate date= NULL,
    @Reminder datetime= NULL,
    @DeadLine date= NULL,
    @Status nvarchar(50)= NULL,
    @Note nvarchar(50) =NULL,
    @Notification int  = NULL
AS
INSERT INTO [MOJ_FollowUp]

   ( [FKStaffID],
    [Subject],
    [SubType],
    [Priority],
    [StartDate],
    [DueDate],
    [Reminder],
    [DeadLine],
    [Status],
    [Note],
    [Notification])
VALUES ( @FKStaffID, @Subject, @SubType, @Priority, @StartDate, @DueDate, @Reminder, @DeadLine, @Status, @Note, @Notification)
GO
/****** Object:  StoredProcedure [dbo].[InsertTransactionDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[InsertTransactionDetails]
@FKMovementMasterID bigint,
@FKDeviceID int
AS
INSERT INTO [MOJ_DeviceMovementDetails]
           ([FKMovementMasterID]
           ,[FKDeviceID])
     VALUES
           (@FKMovementMasterID, 
			@FKDeviceID)

GO
/****** Object:  StoredProcedure [dbo].[InsertTransactionMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO



CREATE proc [dbo].[InsertTransactionMaster]
@FKMovementTypeID int,
           @TicketNo nvarchar(100),
           @FKUpdatedBy int,
           @FKStaffID int,
           @MovementDate datetime,
           @FKBuildingID int,
           @Remarks nvarchar(max),
           @FKStoreID int=null,
		   @MasterID bigint out,
		   @FKEmpID int = null,
           @PurposeID int
AS
INSERT INTO [MOJ_DeviceMovementMaster]
   ([FKMovementTypeID]
           ,[TicketNo]
           ,[FKUpdatedBy]
           ,[FKStaffID]
           ,[MovementDate]
           ,[FKBuildingID]
           ,[Remarks]
           ,[FKStoreID]
		   ,[FKEmpID]
           ,[PurposeID])
		    
     VALUES
           (@FKMovementTypeID ,
           @TicketNo ,
           @FKUpdatedBy ,
           @FKStaffID ,
           @MovementDate ,
           @FKBuildingID ,
           @Remarks ,
           @FKStoreID,
		   @FKEmpID,
           @PurposeID)

Set @MasterID = @@IDENTITY

GO
/****** Object:  StoredProcedure [dbo].[InsertType]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertType]		
           
		  @TypeName nvarchar(100)
           
			
as

INSERT INTO  [dbo].[MOJ_DeviceType]
		 ( [TypeName])

     VALUES
           (@TypeName)

GO
/****** Object:  StoredProcedure [dbo].[InsertTypeStock]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertTypeStock]
		   @JobNo nvarchar(100),
           @EmpName nvarchar(100),
           @FloorNo nvarchar(100),
           @RoomNo nvarchar(100),
           @FKTypeID int,
           @Qty nvarchar(100),
           @StockDate datetime,
           @Remark nvarchar(max)
AS
INSERT INTO [MOJ_TypeInventory]
           ([JobNo]
           ,[EmpName]
           ,[FloorNo]
           ,[RoomNo]
           ,FKDeviceType
           ,[Qty]
           ,[StockDate]
           
           ,[Remark])
     VALUES
           (@JobNo ,
           @EmpName ,
           @FloorNo ,
           @RoomNo ,
           @FKTypeID,
           @Qty ,
           @StockDate ,
           
           @Remark)

GO
/****** Object:  StoredProcedure [dbo].[InsertVendors]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[InsertVendors]
			
           @VendorName nvarchar(100),
           @ContactNumber nvarchar(200),
		 @Email nvarchar(100),
		 @ContactPerson nvarchar(100),
		 @Note nvarchar(100)
as
INSERT INTO [MOJ_Vendors]
           
           ([VendorName]
           ,[ContactNumber]
		   ,[Email]
		   ,[ContactPerson]
		   ,[Note])
     VALUES
           (@VendorName,@ContactNumber, @Email,@ContactPerson,@Note)

GO
/****** Object:  StoredProcedure [dbo].[IsCompSerialExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[IsCompSerialExist] 
@CompSerialNo as nvarchar (50)
as 
select DeviceID from dbo.MOJ_ComponentDisposal where CompSerialNo=@CompSerialNo

GO
/****** Object:  StoredProcedure [dbo].[IsConfidentialDevice]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[IsConfidentialDevice]
    @Keyword NVARCHAR(50) = NULL  -- Search keyword
AS
BEGIN
    -- Validate if the keyword is provided
    IF @Keyword IS NULL
    BEGIN
        RAISERROR ('Keyword cannot be null', 16, 1);
        RETURN;
    END

    -- Check if the device has IsConfidential=1
    SELECT DeviceID
    FROM MOJ_Devices d
    INNER JOIN MOJ_Models m ON d.FKModelID = m.ModelID
    WHERE (d.SerialNumber = @Keyword OR d.AssetTag = @Keyword OR d.DeviceCode = @Keyword)
      AND m.IsConfidential = 1;
END;
GO
/****** Object:  StoredProcedure [dbo].[IsConsumablesStockAvailable]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


create proc [dbo].[IsConsumablesStockAvailable] 
           @FKModelID int,
		   @FKStoreID int
		        
			
as 
declare @Stock int=0
select 
--FKModelID , FKStoreID , ItemName,
 @Stock= (sum (Qty ) -ISNULL( (select sum  (b.IssuedQty ) from MOJ_ConsumableIssueMaster a inner join MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID where a.FKStoreID =MOJ_Consumables.FKStoreID and  b.FKModelID = MOJ_Consumables .FKModelID  group by FKModelID , FKStoreID),0))
 from MOJ_Consumables
 where FKModelID =@FKModelID and FKStoreID=@FKStoreID 
  group by FKModelID , FKStoreID --, ItemName 

  select ISNULL( @Stock,0)
GO
/****** Object:  StoredProcedure [dbo].[IsDAttachmentsExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[IsDAttachmentsExist]
    @MovementMasterID BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  
        CASE 
            WHEN COUNT(*) > 0 THEN 1 
            ELSE 0 
        END AS IsAttachmentExist,
        COUNT(*) AS AttachmentCount
    FROM dbo.MOJ_StoreFiles
    WHERE MovementMasterID = @MovementMasterID;
END


GO
/****** Object:  StoredProcedure [dbo].[IsDeviceCodeExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[IsDeviceCodeExist] 
@AssetTag as nvarchar (50)
as 
select DeviceID from dbo.MOJ_Devices where AssetTag=@AssetTag
GO
/****** Object:  StoredProcedure [dbo].[IsDeviceRegistered]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[IsDeviceRegistered] 

@Keyword as nvarchar(100)
as
select  m.EmpNameEng +'(Job No - '+ m.JobNo+')' from dbo.MOJ_Devices
left join MOJ_Employees M on m.EmpID=MOJ_Devices.FKEmpID
where SerialNumber=@Keyword or DeviceCode=@Keyword or AssetTag=@Keyword
GO
/****** Object:  StoredProcedure [dbo].[IsDPAttachmentsExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[IsDPAttachmentsExist]
    @BatchNo BIGINT
AS
BEGIN
    SET NOCOUNT ON;

    SELECT COUNT(*) AS AttachmentCount
    FROM dbo.MOJ_StoreFiles
    WHERE BatchNo = @BatchNo;
END
GO
/****** Object:  StoredProcedure [dbo].[IsEmpAddedToWatchList]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 


CREATE proc [dbo].[IsEmpAddedToWatchList] 
@EmpID as integer,
@StaffID as integer,
@ListNo as nvarchar(50),
@count INT =0
as 
select  count(*) from dbo.MOJ_EmpWatchList where EmpID= @EmpID and StaffID=@StaffID and ListNo=@ListNo
GO
/****** Object:  StoredProcedure [dbo].[IsEmployeeExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[IsEmployeeExist] 
@IdNo as nvarchar (100)
as 
select EmpID from dbo.MOJ_Employees where IdNo=@IdNo

GO
/****** Object:  StoredProcedure [dbo].[IsEmployeePresent]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


--exec IsEmployeePresent '28435602753' ,'20190404'


CREATE proc [dbo].[IsEmployeePresent]
 @QID nvarchar(50),
 @TodayDate date,
 @count INT =0

 as
 declare @InTime datetime
 declare @OutTime datetime
 
 
  select @count =count(*) ,@OutTime= max(transactiondate),@InTime=min(transactiondate)
  from [TMS].[dbo].[DeviceTransactions] 


  where EmployeeFileNumber=@QID and cast(transactiondate as date) =CAST(getdate() AS date)
 
 
  SELECT CASE WHEN @count =0 THEN '   Absent!   ' ELSE CASE WHEN (@count % 2=0)  then
     'Employee Out '+ CHAR(13)+'Time-'+ RIGHT(CONVERT(varchar(20), @OutTime, 100), 7)
	   
    else
	 'Employee In  '+ CHAR(13)+'Time-'+ RIGHT(CONVERT(varchar(20), @InTime, 100), 7) END 
	end
GO
/****** Object:  StoredProcedure [dbo].[IsModelExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[IsModelExist] 
           @FKManID int,
		   @ModelName nvarchar(100),
           @FKDeviceType int
			
as 
select count(ModelID) from dbo.MOJ_Models where FKManID=@FKManID and FKDeviceType=@FKDeviceType and ModelName=@ModelName

GO
/****** Object:  StoredProcedure [dbo].[IsPOExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[IsPOExist] 
@PONumber as nvarchar (50)
as 
select POID from MOJ_PurchaseOrders where PONumber=@PONumber

GO
/****** Object:  StoredProcedure [dbo].[IsSerialExist]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[IsSerialExist] 
@SerialNumber as nvarchar (50)
as 
select FKStatusID from dbo.MOJ_Devices where SerialNumber=@SerialNumber

GO
/****** Object:  StoredProcedure [dbo].[MOJ_InsertPurchaseOrderItem]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
-- MOJ_InsertPurchaseOrderItem
CREATE PROCEDURE [dbo].[MOJ_InsertPurchaseOrderItem]
    @FKPOID int,
    @FKRequestItemID int,
    @QuantityOrdered int,
    @Remarks nvarchar(50)
AS
BEGIN
    SET NOCOUNT ON;
    
    INSERT INTO MOJ_PurchaseOrderItems (
        FKPOID,
        FKRequestItemID,
        QuantityOrdered,
        Remarks
    )
    VALUES (
        @FKPOID,
        @FKRequestItemID,
        @QuantityOrdered,
        @Remarks
    )
    
    RETURN @@ROWCOUNT
END
GO
/****** Object:  StoredProcedure [dbo].[QuickBackup]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[QuickBackup]
as
DECLARE @NAM AS VARCHAR(100)
DECLARE @NAM2 AS VARCHAR(100)
set @nam='C:\SQL Backup\MOJStore_' + replace(cast( getdate()as nvarchar(50)),':','-') + '.bak'
set @NAM2='D:\SQL Backup\MOJStore_' + replace(cast( getdate()as nvarchar(50)),':','-') + '.bak'
--print @nam
BACKUP DATABASE [MOJStore] TO  DISK = @nam WITH NOFORMAT, NOINIT,  NAME = N'MOJStore-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10

BACKUP DATABASE [MOJStore] TO  DISK = @NAM2 WITH NOFORMAT, NOINIT,  NAME = N'MOJStore-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10

set @nam='C:\Users\s.salam\OneDrive\MOJStore\MOJStore.bak'
--print @nam
BACKUP DATABASE [MOJStore] TO  DISK = @nam WITH NOFORMAT, INIT,  NAME = N'MOJStore-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10
--set @nam='C:\Users\User\OneDrive\MOJStore\MOJStore_' + replace(cast( getdate()as nvarchar(50)),':','-') + '.bak'
--print @nam
--BACKUP DATABASE [MOJStore] TO  DISK = 'C:\Users\s.salam\OneDrive\MOJStore\MOJStore.bak' WITH NOFORMAT, INIT,  NAME = N'MOJStore-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10
--BACKUP DATABASE [MOJStore] TO  DISK = '\\f8n14\My Share\STORE Backup\MOJStore.bak' WITH NOFORMAT, INIT,  NAME = N'MOJStore-Full Database Backup', SKIP, NOREWIND, NOUNLOAD,  STATS = 10



GO
/****** Object:  StoredProcedure [dbo].[R_DeliveryBalance]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create proc [dbo].[R_DeliveryBalance]
as
-- 🔹 Consumable Balances
SELECT 
    'Consumable' AS CategoryName,
    PO.PONumber,
    V.VendorName AS SupplierName,
    M.ModelName,
    DT.TypeName,
    POI.POItemID,
    POI.QuantityOrdered,
    ISNULL(SUM(C.Qty), 0) AS DeliveredQty,
    (POI.QuantityOrdered - ISNULL(SUM(C.Qty), 0)) AS BalanceQty
FROM MOJ_PurchaseOrderItems POI
INNER JOIN MOJ_PurchaseOrders PO ON POI.FKPOID = PO.POID
INNER JOIN MOJ_Vendors V ON PO.SupplierID = V.VendorID
INNER JOIN MOJ_PurchaseRequestItems PRI ON POI.FKRequestItemID = PRI.RequestItemID
INNER JOIN MOJ_Models M ON PRI.ItemID = M.ModelID
INNER JOIN MOJ_DeviceType DT ON M.FKDeviceType = DT.TypeID
LEFT JOIN MOJ_Consumables C ON POI.POItemID = C.FKPOItemID
WHERE PRI.CategoryID = 2
GROUP BY PO.PONumber, V.VendorName, M.ModelName, DT.TypeName, POI.POItemID, POI.QuantityOrdered

UNION ALL

-- 🔹 Device Balances
SELECT 
    'Device' AS CategoryName,
    PO.PONumber,
    V.VendorName AS SupplierName,
    M.ModelName,
    DT.TypeName,
    POI.POItemID,
    POI.QuantityOrdered,
    ISNULL(COUNT(D.DeviceID), 0) AS DeliveredQty,
    (POI.QuantityOrdered - ISNULL(COUNT(D.DeviceID), 0)) AS BalanceQty
FROM MOJ_PurchaseOrderItems POI
INNER JOIN MOJ_PurchaseOrders PO ON POI.FKPOID = PO.POID
INNER JOIN MOJ_Vendors V ON PO.SupplierID = V.VendorID
INNER JOIN MOJ_PurchaseRequestItems PRI ON POI.FKRequestItemID = PRI.RequestItemID
INNER JOIN MOJ_Models M ON PRI.ItemID = M.ModelID
INNER JOIN MOJ_DeviceType DT ON M.FKDeviceType = DT.TypeID
LEFT JOIN MOJ_Devices D ON POI.POItemID = D.FKPOItemID
WHERE PRI.CategoryID = 1
GROUP BY PO.PONumber, V.VendorName, M.ModelName, DT.TypeName, POI.POItemID, POI.QuantityOrdered

ORDER BY CategoryName, PO.PONumber, POI.POItemID;
GO
/****** Object:  StoredProcedure [dbo].[R_GetConsumableItemInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--R_GetStoreInfo 2,null,null,'01/01/2016','12/23/2019',null,null,null,null,true
CREATE proc [dbo].[R_GetConsumableItemInfo]
@StatusId int = null,
@DeviceType int=null,
@ModelId int =null,
@FKStoreID int=null,
@FromDate datetime=null,
@ToDate datetime=null,
@Dept nvarchar(100)=null,
@EmpID int=null,
@PModelID int=null,
@VendorID int=null
AS
--Purchase  Consumable report
if (@StatusId =1)
begin
SELECT  ItemID ID, TypeName , ManName +' - '+ p.ModelName ParentModelName, ItemName , Qty , cast (a.BatchNo as nvarchar (100)) BatchNo,a.EntryDate , VendorName  EmpNameAr, StoreName  ,InvoiceNo, ISNULL(PurchAvg,0) Average  from  MOJ_Consumables a 
inner join MOJ_ConsumableModel d on a.FKModelID  =d.ModelID 
INNER JOIN MOJ_Models p ON d.FKParantModelID = p.ModelID 
INNER JOIN MOJ_Manufactures ON p.FKManID = MOJ_Manufactures.ManID 
INNER JOIN MOJ_DeviceType ON d.FKDeviceType= MOJ_DeviceType.TypeID 
inner join MOJ_Vendors v on a.FKVendorID =v.VendorID 
inner join MOJ_Stores s on a.FKStoreID =s.StoreID 
LEFT JOIN (
select FKModelID, AVG (MAvg .Purchased) PurchAvg from (
select FKModelID,month(EntryDate) mth,sum(Qty) Purchased  from MOJ_Consumables group by FKModelID,month(EntryDate)
) MAvg group by FKModelID )pavg on a.FKModelID =pavg .FKModelID 
where
(@ModelId is null or a.FKModelID =@ModelId )  --2,3 
and (@DeviceType is null or MOJ_DeviceType.TypeID =@DeviceType )
and (@FromDate is null or a.EntryDate > = @FromDate)
and (@ToDate is null or a.EntryDate < = @ToDate)
and (@Dept is null or @Dept ='' or v.VendorName like '%' + @Dept + '%')
and (@FKStoreID is null or @FKStoreID = a.FKStoreID)
and (@PModelID is null or @PModelID = p.ModelID)
and (@VendorID is null or @VendorID=a.FKVendorID)
order by a.EntryDate desc
end
--iSSUED Consumable
else if (@StatusId =2)
begin
SELECT  b.IssueDetailsID ID, TypeName , ManName +' - '+ p.ModelName ParentModelName, ManName + ' - '+ d.ModelName  ItemName , IssuedQty  Qty, b.FKIssueMasterID BatchNo, c.IssueDate EntryDate,e.EmpNameAr , BuildingName  StoreName, e.Dept , ISNULL(IssueAvg,0) Average from   MOJ_ConsumableIssueDetails  b
INNER JOIN MOJ_ConsumableIssueMaster c on b.FKIssueMasterID =c.IssueMasterID 
inner join MOJ_ConsumableModel d on b.FKModelID  =d.ModelID 
INNER JOIN MOJ_Models p ON d.FKParantModelID = p.ModelID 
INNER JOIN MOJ_Manufactures ON p.FKManID = MOJ_Manufactures.ManID 
INNER JOIN MOJ_DeviceType ON d.FKDeviceType= MOJ_DeviceType.TypeID 
left join MOJ_Employees E on c.FKEmpID =e.EmpID 
inner join MOJ_Buildings f on c.FKBuildingID =f.BuildingID 
LEFT JOIN (
select FKModelID, AVG (MAvg .Issued) IssueAvg from (
select FKModelID,month(IssueDate) mth,sum(IssuedQty) Issued  from MOJ_ConsumableIssueDetails a inner join MOJ_ConsumableIssueMaster b on a.FKIssueMasterID= b.IssueMasterID  group by FKModelID,month(IssueDate)
) MAvg group by FKModelID )IAvg on b.FKModelID =IAvg .FKModelID 


where
(@ModelId is null or b.FKModelID =@ModelId )  --2,3 
and (@DeviceType is null or MOJ_DeviceType.TypeID =@DeviceType )
and (@FromDate is null or c.IssueDate > = @FromDate)
and (@ToDate is null or c.IssueDate < = @ToDate)
and (@Dept is null or @Dept ='' or e.Dept like '%' + @Dept + '%')
and (@FKStoreID is null or @FKStoreID = c.FKBuildingID )
and (@EmpID is null or @EmpID=e.EmpID)
and (@PModelID is null or @PModelID = p.ModelID)

order by c.IssueDate desc
END
--Stock  Consumable report
else if (@StatusId =3)
begin
select a.ModelID ID, TypeName , ManName +' - '+ p.ModelName ParentModelName,ManName + ' - '+a.ModelName ItemName , ISNULL(c.Qty,0) - ISNULL(d.IssuedQty,0) Qty ,'' BatchNo,null EntryDate ,''   EmpNameAr,'' StoreName  ,'' InvoiceNo, 0 Average 
--a.*,  c.Qty TotalQty, d.IssuedQty , ISNULL(c.Qty,0) - ISNULL(d.IssuedQty,0) AvailableQty 
from MOJ_ConsumableModel a 
INNER JOIN MOJ_Models p ON a.FKParantModelID = p.ModelID 
INNER JOIN MOJ_Manufactures ON p.FKManID = MOJ_Manufactures.ManID 
INNER JOIN MOJ_DeviceType ON a.FKDeviceType= MOJ_DeviceType.TypeID 
left join 

(select a.FKModelID , SUM(Qty) Qty from MOJ_Consumables a group by  a.FKStoreID ,a.FKModelID) c on a.ModelID =c.FKModelID 
left join 
(select  b.FKModelID ,SUM(IssuedQty )IssuedQty  from MOJ_ConsumableIssueMaster a inner join 
MOJ_ConsumableIssueDetails b on a.IssueMasterID = b.FKIssueMasterID group by a.FKStoreID , b.FKModelID) d on a.ModelID = d.FKModelID 
where
(@ModelId is null or a.ModelID =@ModelId )  --2,3 
and (@DeviceType is null or MOJ_DeviceType.TypeID =@DeviceType )
and (@PModelID is null or @PModelID = p.ModelID)
and ( a.IsOutDated=0 )
order by p.FKManID,p.ModelName
end


--order by DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName


GO
/****** Object:  StoredProcedure [dbo].[R_GetConsumablesInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--R_GetStoreInfo null,null,596,'01/01/2016','19/10/2019',null,null
CREATE proc [dbo].[R_GetConsumablesInfo]
@ItemID int = null,
@ModelId int =null,
@BatchNo bigint =null,
@FromDate datetime=null,
@ToDate datetime=null,
@FKStoreID int=null,
@Dept nvarchar(100)=null

AS
SELECT       MOJ_ConsumableModel.ModelID,  MOJ_ConsumableModel.ModelName,  
CAST(MOJ_Consumables.EntryDate as varchar(12)) EntryDate,
  
			  MOJ_Consumables.Remarks,DeviceTranc.IssueDate,
			  		 
			  e.EmpNameAr+'-'+e.JobNo Custodian,rtrim(e.FloorNo)+' '+rtrim(e.RoomNo) Office,e.Dept,TicketNo
			  
FROM         MOJ_Consumables INNER JOIN
                      MOJ_ConsumableModel ON MOJ_Consumables.FKModelID = MOJ_ConsumableModel.ModelID  
                      
left join (select FKModelID, IssueDate ,FKStoreID FKLStoreID,  
			ISNULL(S.FKBuildingID,M.FKBuildingID ) FKLBuildingID, ISNULL(b.BuildingName,tb.BuildingName ) LBuildingName,
			e.EmpNameAr Custodian,m.TicketNo,FKEmpID 
			from dbo.MOJ_ConsumableIssueMaster M
				inner join dbo.MOJ_ConsumableIssueDetails D on M.IssueDate=D.FKIssueMasterID
				left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
				left join MOJ_Stores S on m.FKStoreID = s.StoreID 
				left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
				left join MOJ_Employees e on m.FKEmpID=e.EmpID
				where d.IssueDetailsID in (select max(IssueDetailsID ) LastTrans 
				from dbo.MOJ_ConsumableIssueDetails D
			group by FKModelID )
) DeviceTranc on  MOJ_Consumables.ItemID = DeviceTranc.FKModelID
left join MOJ_Stores S on MOJ_Consumables.FKStoreID = s.StoreID 
left join MOJ_Employees E on DeviceTranc.FKEmpID=e.EmpID

WHERE (@ModelId is null or MOJ_ConsumableModel.ModelID =@ModelId )  --2,3 
and (@BatchNo is null or BatchNo =@BatchNo )

and (@FromDate is null or isnull(DeviceTranc.IssueDate, MOJ_Consumables.EntryDate) > = @FromDate)
and (@ToDate is null or isnull(DeviceTranc.IssueDate, MOJ_Consumables.EntryDate) < = @ToDate)
and (@Dept is null or @Dept ='' or e.Dept like '%' + @Dept + '%')
 
 order by DeviceTranc.IssueDate desc,MOJ_ConsumableModel.ModelName desc
--order by Office asc, DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName

--and (@Dept is null or @Dept ='' or e.Dept =@Dept)

GO
/****** Object:  StoredProcedure [dbo].[R_GetConsumableTransDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

 
CREATE proc [dbo].[R_GetConsumableTransDetails]
@TransID bigint
as 
SELECT    MOJ_ConsumableIssueDetails.IssueDetailsID,   MOJ_ConsumableIssueDetails.IssuedQty Qty,  MOJ_ConsumableIssueDetails.FKIssueMasterID, 
                      MOJ_ConsumableIssueDetails.FKModelID,MOJ_ConsumableModel.ModelName ItemName,[MOJ_Manufactures].ManName+' - '+MOJ_Models.ModelName ParentModel, MOJ_Models.ModelName,[MOJ_Manufactures].ManName, MOJ_DeviceType .TypeName 
FROM         MOJ_ConsumableIssueDetails INNER JOIN
              MOJ_ConsumableModel ON MOJ_ConsumableIssueDetails.FKModelID = MOJ_ConsumableModel.ModelID  INNER JOIN
			  MOJ_Models on MOJ_ConsumableModel.FKParantModelID = MOJ_Models .ModelID INNER JOIN 
			  [MOJ_Manufactures] ON MOJ_ConsumableModel.FKManID =MOJ_Manufactures.ManID INNER JOIN
               MOJ_DeviceType ON MOJ_ConsumableModel.FKDeviceType = MOJ_DeviceType.TypeID
WHERE     (MOJ_ConsumableIssueDetails.FKIssueMasterID= @TransID)

GO
/****** Object:  StoredProcedure [dbo].[R_GetConsumableTransMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--exec R_GetConsumableTransMaster 162081
CREATE proc [dbo].[R_GetConsumableTransMaster]
@TransID bigint=null
as 
SELECT     MOJ_ConsumableIssueMaster.IssueMasterID,  MOJ_ConsumableIssueMaster.TicketNo, MOJ_ConsumableIssueMaster.IssueDate, 
                      MOJ_ConsumableIssueMaster.Remarks,MOJ_ConsumableIssueMaster.FKEmpID, MOJ_Buildings.BuildingName, MOJ_Staffs.StaffName AS SecondPartyName, MOJ_Staffs.JobNumber AS SecondPartyJobNo, 
                      MOJ_Staffs_1.StaffName AS FirstPartyName, MOJ_Staffs_1.JobNumber AS FirstPartyJobNo,MOJ_Employees.EmpNameAr,MOJ_Employees.JobNo EmpJobNo,MOJ_Employees.Dept,rtrim(MOJ_Employees.FloorNo)+'-'+rtrim(MOJ_Employees.RoomNo) RoomNo
FROM         MOJ_ConsumableIssueMaster INNER JOIN
                      MOJ_Buildings ON MOJ_ConsumableIssueMaster.FKBuildingID = MOJ_Buildings.BuildingID INNER JOIN
                      MOJ_Staffs ON MOJ_ConsumableIssueMaster.FKStaffID = MOJ_Staffs.StaffID left JOIN
					  MOJ_Employees ON MOJ_ConsumableIssueMaster.FKEmpID = MOJ_Employees.EmpID INNER JOIN
                      MOJ_Staffs AS MOJ_Staffs_1 ON MOJ_ConsumableIssueMaster.FKUpdatedBy = MOJ_Staffs_1.StaffID
WHERE     (MOJ_ConsumableIssueMaster.IssueMasterID = @TransID or @TransID is null)

GO
/****** Object:  StoredProcedure [dbo].[R_GetPurchaseInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE Proc [dbo].[R_GetPurchaseInfo]
as
SELECT 
    dbo.MOJ_PurchaseMaster.PurchaseMasterID, 
    dbo.MOJ_PurchaseMaster.BatchNo, 
    dbo.MOJ_DeviceType.TypeName, 
    dbo.MOJ_Devices.DeviceName, 
	COUNT(dbo.MOJ_Devices.DeviceName) AS Qty,
    FORMAT(dbo.MOJ_PurchaseMaster.PurchaseDate, 'dd-MM-yyyy') AS DeliveryDate, 
    dbo.MOJ_Vendors.VendorName, 
    dbo.MOJ_PurchaseMaster.WarrantyPeriod, 
    dbo.MOJ_Devices.WarrantyEndDate
    
FROM 
    dbo.MOJ_Devices 
INNER JOIN 
    dbo.MOJ_Models ON dbo.MOJ_Devices.FKModelID = dbo.MOJ_Models.ModelID 
INNER JOIN 
    dbo.MOJ_DeviceType ON dbo.MOJ_Models.FKDeviceType = dbo.MOJ_DeviceType.TypeID 
INNER JOIN 
    dbo.MOJ_PurchaseMaster ON dbo.MOJ_Devices.BatchNo = dbo.MOJ_PurchaseMaster.BatchNo 
left JOIN 
    dbo.MOJ_Vendors ON dbo.MOJ_PurchaseMaster.FKVendorID = dbo.MOJ_Vendors.VendorID
GROUP BY 
    dbo.MOJ_PurchaseMaster.PurchaseMasterID, 
    dbo.MOJ_PurchaseMaster.BatchNo, 
    dbo.MOJ_DeviceType.TypeName, 
    dbo.MOJ_Devices.DeviceName, 
    dbo.MOJ_PurchaseMaster.PurchaseDate, 
    dbo.MOJ_Vendors.VendorName, 
    dbo.MOJ_PurchaseMaster.WarrantyPeriod, 
    dbo.MOJ_Devices.WarrantyEndDate
	order by TypeName,MOJ_Devices.DeviceName 
	------------------ Purchases by Date Range
	SELECT 
    dbo.MOJ_PurchaseMaster.PurchaseMasterID, 
    dbo.MOJ_PurchaseMaster.BatchNo, 
    dbo.MOJ_DeviceType.TypeName, 
    dbo.MOJ_Devices.DeviceName, 
    FORMAT(dbo.MOJ_PurchaseMaster.PurchaseDate, 'dd-MM-yyyy') AS DeliveryDate, 
    dbo.MOJ_Vendors.VendorName, 
    dbo.MOJ_PurchaseMaster.WarrantyPeriod, 
    dbo.MOJ_Devices.WarrantyEndDate, 
    COUNT(dbo.MOJ_Devices.DeviceName) AS Qty
FROM 
    dbo.MOJ_Devices 
INNER JOIN 
    dbo.MOJ_Models ON dbo.MOJ_Devices.FKModelID = dbo.MOJ_Models.ModelID 
INNER JOIN 
    dbo.MOJ_DeviceType ON dbo.MOJ_Models.FKDeviceType = dbo.MOJ_DeviceType.TypeID 
INNER JOIN 
    dbo.MOJ_PurchaseMaster ON dbo.MOJ_Devices.BatchNo = dbo.MOJ_PurchaseMaster.BatchNo 
LEFT JOIN 
    dbo.MOJ_Vendors ON dbo.MOJ_PurchaseMaster.FKVendorID = dbo.MOJ_Vendors.VendorID
WHERE 
    dbo.MOJ_PurchaseMaster.PurchaseDate >= '2017-01-01' 
    AND dbo.MOJ_PurchaseMaster.PurchaseDate <= GETDATE()
GROUP BY 
    dbo.MOJ_PurchaseMaster.PurchaseMasterID, 
    dbo.MOJ_PurchaseMaster.BatchNo, 
    dbo.MOJ_DeviceType.TypeName, 
    dbo.MOJ_Devices.DeviceName, 
    dbo.MOJ_PurchaseMaster.PurchaseDate, 
    dbo.MOJ_Vendors.VendorName, 
    dbo.MOJ_PurchaseMaster.WarrantyPeriod, 
    dbo.MOJ_Devices.WarrantyEndDate
GO
/****** Object:  StoredProcedure [dbo].[R_GetStoreInfo]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--R_GetStoreInfo 2,null,null,'01/01/2016','12/23/2019',null,null,null,null,true
CREATE proc [dbo].[R_GetStoreInfo]
@StatusId int = null,
@ModelId int =null,
@BatchNo bigint =null,
@FromDate datetime=null,
@ToDate datetime=null,
@SerialNumber nvarchar(200)=null,
@DeviceType int=null,
@FKStoreID int=null,
@Dept nvarchar(100)=null,
@Verified as bit=null

AS
SELECT       MOJ_Devices.DeviceCode, MOJ_DeviceType.TypeName,MOJ_Devices.DeviceName, MOJ_Devices.SerialNumber,MOJ_Devices.WarrantyEndDate, 
 MOJ_Status.StatusName,MOJ_Devices.AssetTag,LBuildingName,MP.BatchNo,mp.WarrantyPeriod,mp.FKVendorID,MP.DeliveryNote,
CAST(MOJ_Devices.EntryDate as varchar(12)) EntryDate,
  
			  MOJ_Devices.Remarks,DeviceTranc.MoveDate,
			  --e.JobNo Custodian,TicketNo,ISNULL(LStoreName, S.StoreName ) StoreName,MOJ_Conditions.ConditionName
			 
			  e.EmpNameAr+'-'+e.JobNo Custodian,rtrim(e.FloorNo)+' '+rtrim(e.RoomNo) Office,e.Dept,TicketNo,ISNULL(LStoreName, S.StoreName ) StoreName,MOJ_Conditions.ConditionName,MOJ_Staffs.StaffName, MOJ_Devices.WarrantyEndDate 
			  --2 Custodian,TicketNo,ISNULL(LStoreName, S.StoreName ) StoreName,MOJ_Conditions.ConditionName

FROM         MOJ_Devices INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
					  MOJ_Staffs on MOJ_Devices.FKUpdatedBy=MOJ_Staffs.StaffID inner join
                      MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID INNER JOIN
                      MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID inner join
					  MOJ_PurchaseMaster MP ON MOJ_Devices.BatchNo =mp .BatchNo INNER JOIN
					  MOJ_Conditions on MOJ_Devices.FKConditionID=MOJ_Conditions.ConditionID

left join (
			select FKDeviceID, MovementDate MoveDate ,FKStoreID FKLStoreID, StoreName LStoreName, 
			ISNULL(S.FKBuildingID,M.FKBuildingID ) FKLBuildingID, ISNULL(b.BuildingName,tb.BuildingName ) LBuildingName,
			e.EmpNameAr Custodian,m.TicketNo 
			from dbo.MOJ_DeviceMovementMaster M
				inner join dbo.MOJ_DeviceMovementDetails D on M.MovementMasterID=D.FKMovementMasterID
				left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
				left join MOJ_Stores S on m.FKStoreID = s.StoreID 
				left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
				left join MOJ_Employees e on m.FKEmpID=e.EmpID
				where d.MovementDetailsID in (select max(MovementDetailsID ) LastTrans 
				from dbo.MOJ_DeviceMovementDetails D
			group by FKDeviceID)
) DeviceTranc on  MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID
left join MOJ_Stores S on MOJ_Devices.FKStoreID = s.StoreID 
left join MOJ_Employees E on MOJ_Devices.FKEmpID=e.EmpID
WHERE (FKStatusID = @StatusId or @StatusId is null) 
and  (@ModelId is null or MOJ_Models.ModelID =@ModelId )  --2,3 
and (@BatchNo is null or mp.BatchNo =@BatchNo )
and (@DeviceType is null or MOJ_DeviceType.TypeID =@DeviceType )
and (@FromDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) > = @FromDate)
and (@ToDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) < = @ToDate)
and (@SerialNumber is null or SerialNumber like '%' + @SerialNumber + '%')
and (@Dept is null or @Dept ='' or e.Dept like '%' + @Dept + '%')
and (@FKStoreID is null or @FKStoreID = (CASE WHEN FKStatusID=2 THEN FKLBuildingID ELSE ISNULL(FKLStoreID,mp.FKStoreID) END ))
and (@Verified is null or MOJ_Devices.Verified =@Verified)

---1= in store 2=issued;  3= Disposed


order by DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName
--order by MOJ_Devices.DeviceName
--order by Office asc, DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName

--and (@Dept is null or @Dept ='' or e.Dept =@Dept)

GO
/****** Object:  StoredProcedure [dbo].[R_GetStoreInfoExt]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
/**R_GetStoreInfoExt 1,null,null,'01/01/2022','07/14/2024',null,'3,14,20,21,22,24,29',null,null,null,1,1**/
--R_GetStoreInfoExt 2,null,null,'11/11/2017','12/09/2025',null,'8,7,59',null,null,null,3,1
CREATE proc [dbo].[R_GetStoreInfoExt]
@StatusId int = null,
@ModelId varchar(500)=null,
@BatchNo bigint =null,
@FromDate datetime=null,
@ToDate datetime=null,
@SerialNumber nvarchar(200)=null,
@DeviceType varchar(500)=null,
@FKStoreID nvarchar(200)=null,
@Dept nvarchar(100)=null,
@Verified as bit=null,
@OrdBy as int=null,
@Designation as int=null
AS
SELECT       MOJ_Devices.DeviceCode, MOJ_DeviceType.TypeName,MOJ_Devices.DeviceName, MOJ_Devices.SerialNumber, 
 MOJ_Status.StatusName,MOJ_Devices.AssetTag,LBuildingName,
CAST(MOJ_Devices.EntryDate as varchar(12)) EntryDate,
  
			  MOJ_Devices.Remarks,DeviceTranc.MoveDate,
			  --e.JobNo Custodian,TicketNo,ISNULL(LStoreName, S.StoreName ) StoreName,MOJ_Conditions.ConditionName
			 
			  e.EmpNameEng Custodian,JobNo,rtrim(ltrim(e.FloorNo))+'-'+rtrim(rtrim(e.RoomNo)) Office,e.Dept, TicketNo,ISNULL(LStoreName, e.Dept ) StoreName,MOJ_Conditions.ConditionName
			  --2 Custodian,TicketNo,ISNULL(LStoreName, S.StoreName ) StoreName,MOJ_Conditions.ConditionName

FROM         MOJ_Devices INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
                      MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID INNER JOIN
                      MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID inner join
					  MOJ_Conditions on MOJ_Devices.FKConditionID=MOJ_Conditions.ConditionID

left join (
			select FKDeviceID, MovementDate MoveDate ,FKStoreID FKLStoreID, StoreName LStoreName, 
			ISNULL(S.FKBuildingID,M.FKBuildingID ) FKLBuildingID, ISNULL(b.BuildingName,tb.BuildingName ) LBuildingName,
			e.EmpNameAr Custodian,m.TicketNo 
			from dbo.MOJ_DeviceMovementMaster M
				inner join dbo.MOJ_DeviceMovementDetails D on M.MovementMasterID=D.FKMovementMasterID
				left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
				left join MOJ_Stores S on m.FKStoreID = s.StoreID 
				left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
				left join MOJ_Employees e on m.FKEmpID=e.EmpID
				where d.MovementDetailsID in (select max(MovementDetailsID ) LastTrans 
				from dbo.MOJ_DeviceMovementDetails D
			group by FKDeviceID)
) DeviceTranc on  MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID
left join MOJ_Stores S on MOJ_Devices.FKStoreID = s.StoreID 
left join MOJ_Employees E on MOJ_Devices.FKEmpID=e.EmpID
WHERE (FKStatusID = @StatusId or @StatusId is null) 
and (@ModelId is null or MOJ_Models.ModelID in (select * from dbo.fnSplit(@ModelId,',')) )

and (@BatchNo is null or BatchNo =@BatchNo )
and (@DeviceType is null or MOJ_DeviceType.TypeID in (select * from dbo.fnSplit(@DeviceType,',')) )
and (@FromDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) > = @FromDate)
and (@ToDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) < = @ToDate)
and (@SerialNumber is null or SerialNumber like '%' + @SerialNumber + '%')
and (@Dept is null or @Dept ='' or e.Dept like '%' + @Dept + '%')
and (@FKStoreID is null or  ( CASE WHEN FKStatusID=2 THEN FKLBuildingID ELSE ISNULL(FKLStoreID,FKStoreID) END )in (select * from dbo.fnSplit(@FKStoreID,',')))
and (@Verified is null or MOJ_Devices.Verified =@Verified)
and (( @Designation=1 ) or
(@Designation=2 and (e.JobTitle LIKE N'%مساعد %' or e.JobTitle like N'مدير%' or e.JobTitle like N'رئيس قسم%' or e.JobTitle like N'وكيل%') and  e.JobTitle IS NOT NULL and DATALENGTH(e.JobTitle) > 0) or
(@Designation=3 and(e.JobTitle LIKE   N'وكيل وزارة العدل%'))or
(@Designation=4 and(e.JobTitle LIKE N'%وكيل الوزارة المساعد%'))or
(@Designation=5 and(e.JobTitle LIKE N'مدير%'))or
(@Designation=6 and(e.JobTitle LIKE N'%مساعد مدير %')) or
(@Designation=7 and e.JobTitle like N'رئيس قسم%') or
(@Designation=8 and (e.JobTitle not LIKE N'%مساعد %' and e.JobTitle not like N'مدير%' and e.JobTitle not like N'رئيس قسم%' and e.JobTitle not like N'وكيل%') and  e.JobTitle IS NOT NULL and DATALENGTH(e.JobTitle) > 0) )

--order by ModelName asc
--order by Office asc, MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName,DeviceTranc.MoveDate desc
--order by DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName

order by
 case when @OrdBy=1 then DeviceName  end asc,
 case when @OrdBy=2 then TypeName  end asc ,
 case when @OrdBy=3 then  Dept   end asc ,
 case when @OrdBy=4 then LBuildingName  end asc,
 case when @OrdBy=5 then ( MoveDate) end desc
 
---1= in store 2=issued;  3= Disposed
GO
/****** Object:  StoredProcedure [dbo].[R_GetStoreInfoExtCustomeReport]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--R_GetStoreInfoExt-CustomeReport 2,'35',null,'11/11/2017','07/22/2024',null,null,null,null,null,3,1
create proc [dbo].[R_GetStoreInfoExtCustomeReport]
@StatusId int = null,
@ModelId varchar(500)=null,
@BatchNo bigint =null,
@FromDate datetime=null,
@ToDate datetime=null,
@SerialNumber nvarchar(200)=null,
@DeviceType varchar(500)=null,
@FKStoreID nvarchar(200)=null,
@Dept nvarchar(100)=null,
@Verified as bit=null,
@OrdBy as int=null,
@Designation as int=null
AS
SELECT       MOJ_Devices.DeviceCode, MOJ_DeviceType.TypeName,MOJ_Devices.DeviceName, MOJ_Devices.SerialNumber, 
 MOJ_Status.StatusName,MOJ_Devices.AssetTag,LBuildingName,
CAST(MOJ_Devices.EntryDate as varchar(12)) EntryDate, MOJ_Devices.Remarks,DeviceTranc.MoveDate,e.EmpNameEng Custodian,JobNo,e.TelNo,e.Location CurrentLocation,rtrim(ltrim(e.FloorNo))+'-'+rtrim(rtrim(e.RoomNo)) Office,e.FloorNo,e.Dept,TicketNo,ISNULL(LStoreName, e.Dept ) StoreName,MOJ_Conditions.ConditionName
			
FROM         MOJ_Devices INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
                      MOJ_Manufactures ON MOJ_Models.FKManID = MOJ_Manufactures.ManID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID INNER JOIN
                      MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID inner join
					  MOJ_Conditions on MOJ_Devices.FKConditionID=MOJ_Conditions.ConditionID

left join (
			select FKDeviceID, MovementDate MoveDate ,FKStoreID FKLStoreID, StoreName LStoreName, 
			ISNULL(S.FKBuildingID,M.FKBuildingID ) FKLBuildingID, ISNULL(b.BuildingName,tb.BuildingName ) LBuildingName,
			e.EmpNameAr Custodian,m.TicketNo 
			from dbo.MOJ_DeviceMovementMaster M
				inner join dbo.MOJ_DeviceMovementDetails D on M.MovementMasterID=D.FKMovementMasterID
				left join MOJ_Buildings tb on m.FKBuildingID = tb.BuildingID 
				left join MOJ_Stores S on m.FKStoreID = s.StoreID 
				left join MOJ_Buildings b on s.FKBuildingID = b.BuildingID 
				left join MOJ_Employees e on m.FKEmpID=e.EmpID
				where d.MovementDetailsID in (select max(MovementDetailsID ) LastTrans 
				from dbo.MOJ_DeviceMovementDetails D
			group by FKDeviceID)
) DeviceTranc on  MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID
left join MOJ_Stores S on MOJ_Devices.FKStoreID = s.StoreID 
left join MOJ_Employees E on MOJ_Devices.FKEmpID=e.EmpID
WHERE (FKStatusID = @StatusId or @StatusId is null) 
and (@ModelId is null or MOJ_Models.ModelID in (select * from dbo.fnSplit(@ModelId,',')) )

and (@BatchNo is null or BatchNo =@BatchNo )
and (@DeviceType is null or MOJ_DeviceType.TypeID in (select * from dbo.fnSplit(@DeviceType,',')) )
and (@FromDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) > = @FromDate)
and (@ToDate is null or isnull(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) < = @ToDate)
and (@SerialNumber is null or SerialNumber like '%' + @SerialNumber + '%')
and (@Dept is null or @Dept ='' or e.Dept like '%' + @Dept + '%')
and (@FKStoreID is null or  ( CASE WHEN FKStatusID=2 THEN FKLBuildingID ELSE ISNULL(FKLStoreID,FKStoreID) END )in (select * from dbo.fnSplit(@FKStoreID,',')))
and (@Verified is null or MOJ_Devices.Verified =@Verified)
and (( @Designation=1 ) or
(@Designation=2 and (e.JobTitle LIKE N'%مساعد %' or e.JobTitle like N'مدير%' or e.JobTitle like N'رئيس قسم%' or e.JobTitle like N'وكيل%') and  e.JobTitle IS NOT NULL and DATALENGTH(e.JobTitle) > 0) or
(@Designation=3 and(e.JobTitle LIKE   N'وكيل وزارة العدل%'))or
(@Designation=4 and(e.JobTitle LIKE N'%وكيل الوزارة المساعد%'))or
(@Designation=5 and(e.JobTitle LIKE N'مدير%'))or
(@Designation=6 and(e.JobTitle LIKE N'%مساعد مدير %')) or
(@Designation=7 and e.JobTitle like N'رئيس قسم%') or
(@Designation=8 and (e.JobTitle not LIKE N'%مساعد %' and e.JobTitle not like N'مدير%' and e.JobTitle not like N'رئيس قسم%' and e.JobTitle not like N'وكيل%') and  e.JobTitle IS NOT NULL and DATALENGTH(e.JobTitle) > 0) )



--order by ModelName asc

--order by Office asc, MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName,DeviceTranc.MoveDate desc
--order by DeviceTranc.MoveDate desc,MOJ_DeviceType.TypeName,MOJ_Manufactures.ManName

order by
 case when @OrdBy=1 then DeviceName  end asc,
 case when @OrdBy=2 then TypeName  end asc ,
 case when @OrdBy=3 then  Dept   end asc ,
 case when @OrdBy=4 then LBuildingName  end asc,
 case when @OrdBy=5 then ( MoveDate) end desc
 
  
 

  
  
---1= in store 2=issued;  3= Disposed
GO
/****** Object:  StoredProcedure [dbo].[R_GetStoreInfoExtSummary]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[R_GetStoreInfoExtSummary]
    @StatusId int = null,
    @ModelId varchar(500) = null,
    @DeviceType varchar(500) = null,
    @FKStoreID nvarchar(200) = null,
    @Dept nvarchar(100) = null,
    @Verified bit = null,
    @FromDate datetime = null,
    @ToDate datetime = null,
    @OrdBy int = null,
    @Designation int = null
AS
BEGIN
    SELECT 
        DT.TypeName AS DeviceType,
        D.DeviceName AS DeviceModel,
        COUNT(*) AS Count
    FROM MOJ_Devices D
    INNER JOIN MOJ_Models M ON D.FKModelID = M.ModelID
    INNER JOIN MOJ_DeviceType DT ON M.FKDeviceType = DT.TypeID
    INNER JOIN MOJ_Status S ON D.FKStatusID = S.StatusID
    LEFT JOIN MOJ_Employees E ON D.FKEmpID = E.EmpID
    LEFT JOIN MOJ_Stores St ON D.FKStoreID = St.StoreID
    WHERE (@StatusId IS NULL OR D.FKStatusID = @StatusId)
      AND (@ModelId IS NULL OR M.ModelID IN (SELECT * FROM dbo.fnSplit(@ModelId,',')))
      AND (@DeviceType IS NULL OR DT.TypeID IN (SELECT * FROM dbo.fnSplit(@DeviceType,',')))
      AND (@FKStoreID IS NULL OR D.FKStoreID IN (SELECT * FROM dbo.fnSplit(@FKStoreID,',')))
      AND (@Dept IS NULL OR E.Dept LIKE '%' + @Dept + '%')
      AND (@Verified IS NULL OR D.Verified = @Verified)
      AND (@FromDate IS NULL OR D.EntryDate >= @FromDate)
      AND (@ToDate IS NULL OR D.EntryDate <= @ToDate)
    GROUP BY DT.TypeName, D.DeviceName
    ORDER BY
        CASE WHEN @OrdBy = 1 THEN D.DeviceName END ASC,
        CASE WHEN @OrdBy = 2 THEN DT.TypeName END ASC
END
GO
/****** Object:  StoredProcedure [dbo].[R_GetStoreInfoSummary]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[R_GetStoreInfoSummary]
    @StatusId int = NULL,
    @ModelId varchar(500) = NULL,
    @BatchNo bigint = NULL,
    @FromDate datetime = NULL,
    @ToDate datetime = NULL,
    @SerialNumber nvarchar(200) = NULL,
    @DeviceType varchar(500) = NULL,
    @FKStoreID nvarchar(200) = NULL,
    @Dept nvarchar(100) = NULL,
    @Verified bit = NULL,
    @OrdBy int = NULL,
    @Designation int = NULL
AS
BEGIN
    SET NOCOUNT ON;

    SELECT  
        MOJ_Status.StatusName,
        MOJ_DeviceType.TypeName,
        MOJ_Models.ModelName,
        ISNULL(E.Dept, 'N/A') AS Dept,
        -- Conditional location: store if status=1, building if status=2
        CASE 
            WHEN MOJ_Devices.FKStatusID = 1 THEN ISNULL(DeviceTranc.LStoreName, S.StoreName)
            WHEN MOJ_Devices.FKStatusID = 2 THEN ISNULL(DeviceTranc.LBuildingName, 'N/A')
            ELSE 'N/A'
        END AS Location,
        COUNT(MOJ_Devices.DeviceID) AS Total
    FROM MOJ_Devices
    INNER JOIN MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID
    INNER JOIN MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID
    INNER JOIN MOJ_Status ON MOJ_Devices.FKStatusID = MOJ_Status.StatusID
    LEFT JOIN (
        SELECT FKDeviceID, MAX(MovementDetailsID) AS LastTrans, MAX(MovementDate) AS MoveDate,
               FKStoreID, StoreName AS LStoreName, ISNULL(b.BuildingName, tb.BuildingName) AS LBuildingName
        FROM MOJ_DeviceMovementDetails D
        INNER JOIN MOJ_DeviceMovementMaster M ON D.FKMovementMasterID = M.MovementMasterID
        LEFT JOIN MOJ_Stores S ON M.FKStoreID = S.StoreID
        LEFT JOIN MOJ_Buildings b ON S.FKBuildingID = b.BuildingID
        LEFT JOIN MOJ_Buildings tb ON M.FKBuildingID = tb.BuildingID
        GROUP BY FKDeviceID, FKStoreID, StoreName, b.BuildingName, tb.BuildingName
    ) DeviceTranc ON MOJ_Devices.DeviceID = DeviceTranc.FKDeviceID
    LEFT JOIN MOJ_Employees E ON MOJ_Devices.FKEmpID = E.EmpID
    LEFT JOIN MOJ_Stores S ON MOJ_Devices.FKStoreID = S.StoreID
    WHERE (@StatusId IS NULL OR FKStatusID = @StatusId)
      AND (@ModelId IS NULL OR MOJ_Models.ModelID IN (SELECT * FROM dbo.fnSplit(@ModelId,',')))
      AND (@BatchNo IS NULL OR BatchNo = @BatchNo)
      AND (@DeviceType IS NULL OR MOJ_DeviceType.TypeID IN (SELECT * FROM dbo.fnSplit(@DeviceType,',')))
      AND (@FromDate IS NULL OR ISNULL(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) >= @FromDate)
      AND (@ToDate IS NULL OR ISNULL(DeviceTranc.MoveDate, MOJ_Devices.EntryDate) <= @ToDate)
      AND (@SerialNumber IS NULL OR SerialNumber LIKE '%' + @SerialNumber + '%')
      AND (@Dept IS NULL OR @Dept = '' OR E.Dept LIKE '%' + @Dept + '%')
     AND (@FKStoreID IS NULL OR 
     (CASE 
         WHEN MOJ_Devices.FKStatusID = 2 THEN ISNULL(DeviceTranc.LBuildingName, 'N/A') 
         ELSE ISNULL(DeviceTranc.FKStoreID, MOJ_Devices.FKStoreID) 
      END) IN (SELECT * FROM dbo.fnSplit(@FKStoreID,',')))
      AND (@Verified IS NULL OR MOJ_Devices.Verified = @Verified)
      AND (
          @Designation = 1 OR
          (@Designation = 2 AND (E.JobTitle LIKE N'%مساعد %' OR E.JobTitle LIKE N'مدير%' OR E.JobTitle LIKE N'رئيس قسم%' OR E.JobTitle LIKE N'وكيل%') AND E.JobTitle IS NOT NULL AND DATALENGTH(E.JobTitle) > 0) OR
          (@Designation = 3 AND E.JobTitle LIKE N'وكيل وزارة العدل%') OR
          (@Designation = 4 AND E.JobTitle LIKE N'%وكيل الوزارة المساعد%') OR
          (@Designation = 5 AND E.JobTitle LIKE N'مدير%') OR
          (@Designation = 6 AND E.JobTitle LIKE N'%مساعد مدير %') OR
          (@Designation = 7 AND E.JobTitle LIKE N'رئيس قسم%') OR
          (@Designation = 8 AND (E.JobTitle NOT LIKE N'%مساعد %' AND E.JobTitle NOT LIKE N'مدير%' AND E.JobTitle NOT LIKE N'رئيس قسم%' AND E.JobTitle NOT LIKE N'وكيل%') AND E.JobTitle IS NOT NULL AND DATALENGTH(E.JobTitle) > 0)
      )
    GROUP BY MOJ_Status.StatusName, MOJ_DeviceType.TypeName, MOJ_Models.ModelName, E.Dept,
             CASE 
                WHEN MOJ_Devices.FKStatusID = 1 THEN ISNULL(DeviceTranc.LStoreName, S.StoreName)
                WHEN MOJ_Devices.FKStatusID = 2 THEN ISNULL(DeviceTranc.LBuildingName, 'N/A')
                ELSE 'N/A'
             END
    ORDER BY 
        CASE WHEN @OrdBy = 1 THEN MOJ_Status.StatusName END,
        CASE WHEN @OrdBy = 2 THEN MOJ_DeviceType.TypeName END,
        CASE WHEN @OrdBy = 3 THEN MOJ_Models.ModelName END,
        CASE WHEN @OrdBy = 4 THEN E.Dept END,
        CASE WHEN @OrdBy = 5 THEN 
            CASE 
                WHEN MOJ_Devices.FKStatusID = 1 THEN ISNULL(DeviceTranc.LStoreName, S.StoreName)
                WHEN MOJ_Devices.FKStatusID = 2 THEN ISNULL(DeviceTranc.LBuildingName, 'N/A')
                ELSE 'N/A'
            END
        END
END
GO
/****** Object:  StoredProcedure [dbo].[R_GetStorePurchaseData]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

--R_GetStorePurchaseData null,null,'01/01/2025','06/05/2025',null,null
CREATE proc [dbo].[R_GetStorePurchaseData]
@ModelId int =null,
@BatchNo bigint =null,
@FromDate datetime=null,
@ToDate datetime=null,
@DeviceType int=null,
@VendorID int=null

AS
SELECT [PurchaseBatchNo] BatchNo
      ,[VendorName] 
      ,[PurchaseDate] EntryDate
      ,[DeviceType] TypeName
      ,[Model] DeviceName
      ,[Quantity]  FROM [MOJ_PurchaseReport_Devices] A
WHERE (@ModelId is null or A.ModelID =@ModelId )  --2,3 
and (@BatchNo is null or A.PurchaseBatchNo =@BatchNo )
and (@DeviceType is null or A.TypeID =@DeviceType )
and (@FromDate is null or  CONVERT(DATETIME, [PurchaseDate], 105) > = @FromDate)
and (@ToDate is null or CONVERT(DATETIME, [PurchaseDate], 105) < = @ToDate)
and (@VendorID is null or @VendorID = VendorID)
order by a.purchasebatchno asc
--order by a.PurchaseBatchNo asc,A.PurchaseDate desc,A.DeviceType,A.Model
GO
/****** Object:  StoredProcedure [dbo].[R_GetTransDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[R_GetTransDetails]
@TransID bigint
as 
SELECT     MOJ_DeviceMovementDetails.MovementDetailsID, MOJ_Devices.DeviceCode,MOJ_Devices.AssetTag, MOJ_Devices.DeviceName, MOJ_Devices.SerialNumber, MOJ_DeviceType.TypeName, MOJ_DeviceMovementDetails.FKMovementMasterID, 
                      MOJ_DeviceMovementDetails.FKDeviceID
FROM         MOJ_DeviceMovementDetails INNER JOIN
                      MOJ_Devices ON MOJ_DeviceMovementDetails.FKDeviceID = MOJ_Devices.DeviceID INNER JOIN
                      MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID INNER JOIN
                      MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID
WHERE     (MOJ_DeviceMovementDetails.FKMovementMasterID = @TransID)
order by MOJ_DeviceType.TypeName
GO
/****** Object:  StoredProcedure [dbo].[R_GetTransMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--exec R_GetTransMaster 162081
CREATE proc [dbo].[R_GetTransMaster]
@TransID bigint=null
as 
SELECT     MOJ_DeviceMovementMaster.MovementMasterID, MOJ_DeviceMovementMaster.FKMovementTypeID, MOJ_DeviceMovementMaster.TicketNo, MOJ_DeviceMovementMaster.MovementDate, 
                      MOJ_DeviceMovementMaster.Remarks,MOJ_DeviceMovementMaster.FKEmpID, MOJ_Buildings.BuildingName, MOJ_Staffs.StaffName AS SecondPartyName, MOJ_Staffs.JobNumber AS SecondPartyJobNo, 
                      MOJ_Staffs_1.StaffName AS FirstPartyName, MOJ_Staffs_1.JobNumber AS FirstPartyJobNo,MOJ_Employees.EmpNameAr,MOJ_Employees.JobNo EmpJobNo,MOJ_Employees.Dept,rtrim(MOJ_Employees.FloorNo)+'-'+rtrim(MOJ_Employees.RoomNo) RoomNo
FROM         MOJ_DeviceMovementMaster INNER JOIN
                      MOJ_Buildings ON MOJ_DeviceMovementMaster.FKBuildingID = MOJ_Buildings.BuildingID INNER JOIN
                      MOJ_Staffs ON MOJ_DeviceMovementMaster.FKStaffID = MOJ_Staffs.StaffID left JOIN
					  MOJ_Employees ON MOJ_DeviceMovementMaster.FKEmpID = MOJ_Employees.EmpID INNER JOIN
                      MOJ_Staffs AS MOJ_Staffs_1 ON MOJ_DeviceMovementMaster.FKUpdatedBy = MOJ_Staffs_1.StaffID
WHERE     (MOJ_DeviceMovementMaster.MovementMasterID = @TransID or @TransID is null)

GO
/****** Object:  StoredProcedure [dbo].[R2_GetConsumableTransDetails]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[R2_GetConsumableTransDetails]
   @Keyword NVARCHAR(255)
AS
BEGIN
    SET NOCOUNT ON;

DECLARE @Stock INT =(SELECT SUM (Qty ) FROM MOJ_Consumables x WHERE x.FKModelID = @Keyword)-  (SELECT SUM (IssuedQty ) FROM MOJ_ConsumableIssueDetails x WHERE x.FKModelID=@Keyword)


SELECT ModelID,ItemName , VendorName ,FORMAT(c.EntryDate, 'dd-MM-yyyy') AS EntryDate,c.Qty PurchaseQty,
case when @Stock < MAvg THEN MAvg - @Stock ELSE 0 END ExpectedByAvg,case when @Stock < ISNULL(SixMonth.qty,0) THEN ISNULL(SixMonth.qty,0) - @Stock ELSE 0 END ExpBySixM
FROM MOJ_ConsumableModel CM
    INNER JOIN MOJ_Consumables C ON C.FKModelID = CM.ModelID
    LEFT JOIN MOJ_Vendors V ON V.VendorID = C.FKVendorID  
	left join (	select FKModelID,cast(round(AVG(M.qty),0) as int) MAvg from (
	select FKModelID,DATEADD(month, DATEDIFF(month, 0, y.IssueDate), 0) mon , sum(cast(IssuedQty as decimal)) qty 
	from MOJ_ConsumableIssueDetails x inner join MOJ_ConsumableIssueMaster y on x.FKIssueMasterID =y.IssueMasterID 
	where IssueDate < DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)  and FKModelID =@Keyword
	group by FKModelID,DATEADD(month, DATEDIFF(month, 0, y.IssueDate), 0) 
	)M group by M.FKModelID ) MAV ON c.FKModelID =MAV.FKModelID
	left join (	select FKModelID, sum(IssuedQty) qty from MOJ_ConsumableIssueDetails x inner join MOJ_ConsumableIssueMaster y on x.FKIssueMasterID =y.IssueMasterID 
	where IssueDate < DATEADD(month, DATEDIFF(month, 0, GETDATE()), 0)  and IssueDate > DATEADD(month, DATEDIFF(month, 0,dateadd(MM,-6,GETDATE()) ), 0) 
	group by FKModelID ) SixMonth on c.FKModelID =SixMonth.FKModelID 
    WHERE cm.ModelID=@Keyword
	End
GO
/****** Object:  StoredProcedure [dbo].[ReportsInventory]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE   PROCEDURE [dbo].[ReportsInventory]
AS
BEGIN
    SET NOCOUNT ON;
    --Remaining Devices Stock (Instore,Desposed)

SELECT         dbo.MOJ_Devices.DeviceName,dbo.MOJ_DeviceType.TypeName,  dbo.MOJ_Devices.SerialNumber, isnull (dbo.MOJ_Devices.AssetTag,'') as ServiceTag, dbo.MOJ_Status.StatusName, dbo.MOJ_Conditions.ConditionName
FROM            dbo.MOJ_Devices INNER JOIN
                         dbo.MOJ_Models ON dbo.MOJ_Devices.FKModelID = dbo.MOJ_Models.ModelID INNER JOIN
                         dbo.MOJ_DeviceType ON dbo.MOJ_Models.FKDeviceType = dbo.MOJ_DeviceType.TypeID INNER JOIN
                         dbo.MOJ_Manufactures ON dbo.MOJ_Models.FKManID = dbo.MOJ_Manufactures.ManID INNER JOIN
                         dbo.MOJ_Status ON dbo.MOJ_Devices.FKStatusID = dbo.MOJ_Status.StatusID INNER JOIN
                         dbo.MOJ_Conditions ON dbo.MOJ_Devices.FKConditionID = dbo.MOJ_Conditions.ConditionID
WHERE        (dbo.MOJ_Devices.FKStatusID = 1 or dbo.MOJ_Devices.FKStatusID = 3) and Verified=1
ORDER BY typename,dbo.MOJ_Models.ModelName

    --Remaining Consumables Stock 
    ;WITH ConsumableStock AS
    (
        SELECT
            CM.ModelID,
            MAN.ManName + ' - ' + MM.ModelName AS ParentModel,
            DT.TypeName,
            cm.Location,
            CM.ModelName AS ConsumableModel,

            ISNULL(
                (
                    SELECT SUM(C.Qty)
                    FROM dbo.MOJ_Consumables AS C
                    WHERE C.FKModelID = CM.ModelID
                ), 0)
            -
            ISNULL(
                (
                    SELECT SUM(ID.IssuedQty)
                    FROM dbo.MOJ_ConsumableIssueDetails AS ID
                    INNER JOIN dbo.MOJ_ConsumableIssueMaster AS IM
                        ON ID.FKIssueMasterID = IM.IssueMasterID
                    WHERE ID.FKModelID = CM.ModelID
                ), 0) AS Stock,

            ISNULL(
                (
                    SELECT COUNT(D.DeviceID)
                    FROM dbo.MOJ_Devices AS D
                    WHERE D.FKModelID = CM.FKParantModelID
                      AND D.FKStatusID = 2
                ), 0) AS IssuedPModel

        FROM dbo.MOJ_ConsumableModel AS CM
        INNER JOIN dbo.MOJ_DeviceType AS DT
            ON CM.FKDeviceType = DT.TypeID
        INNER JOIN dbo.MOJ_Manufactures AS MAN
            ON CM.FKManID = MAN.ManID
        INNER JOIN dbo.MOJ_Models AS MM
            ON CM.FKParantModelID = MM.ModelID
             WHERE CM.IsOutDated = 0
    )
 
    SELECT
        ParentModel,
        TypeName,
        ConsumableModel,
        Stock,
        --IssuedPModel,
        ISNULL(Location, 'Khaleej-7') AS Location
    FROM ConsumableStock
    WHERE Stock > 0  
    ORDER BY
        ParentModel,
        TypeName,
        ConsumableModel;

END
GO
/****** Object:  StoredProcedure [dbo].[ReportsMOJStore]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
--Point 3
--الأجهزة المصروفة        
--All Registered Devices of employees
CREATE Proc [dbo].[ReportsMOJStore]
as 
SELECT
    MOJ_Employees.EmpNameEng AS EmployeeName,
    JobNo,
    LTRIM(RTRIM(ISNULL(MOJ_Employees.FloorNo, 'NA'))) + '-' + LTRIM(RTRIM(ISNULL(MOJ_Employees.RoomNo, 'NA'))) AS Office,
    dept,
    MOJ_Devices.DeviceName,
    MOJ_Devices.SerialNumber,
    MOJ_Devices.AssetTag,
       MOJ_DeviceType.TypeName AS DeviceType 
        
    FROM MOJ_Devices
INNER JOIN MOJ_Employees ON MOJ_Devices.FKEmpID = MOJ_Employees.EmpID
INNER JOIN MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID
INNER JOIN MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID
WHERE not MOJ_Employees.Verified is null
ORDER BY Office, Dept,EmployeeName;
-----------------------
--Point 4
-- الاجهزة التى تم تركيبها للموظفين فى الفترة من 1/07/2024 الى 25/09/2024     

--Issued Devices Details in specific period

--		 R_GetStoreInfoExt 2,null,null,'07/01/2024','09/09/2024',null,null,null,null,null,3,1

----------------------------
--Point 4
-- الأجهزة التي تم ازالتها من الموظفين 1/07/2024 الى 25/09/2024 
--Returned  Devices Details in specific period

--issued

--		R_GetStoreInfoExt 1,null,null,'07/01/2024','09/09/2024',null,null,null,null,null,3,1

--disposed

--		R_GetStoreInfoExt 3,null,null,'07/01/2024','09/09/2024',null,null,null,null,null,3,1

----------------------------
--Point 6
--الأجهزة المصروفة       
--All Registered Devices of employees

SELECT
    MOJ_Employees.EmpNameEng AS EmployeeName,
    JobNo,
    LTRIM(RTRIM(ISNULL(MOJ_Employees.FloorNo, 'NA'))) + '-' + LTRIM(RTRIM(ISNULL(MOJ_Employees.RoomNo, 'NA'))) AS Office,
    dept,
    MOJ_Devices.DeviceName,
    MOJ_Devices.SerialNumber,
    MOJ_Devices.AssetTag,
       MOJ_DeviceType.TypeName AS DeviceType 
        
    FROM MOJ_Devices
INNER JOIN MOJ_Employees ON MOJ_Devices.FKEmpID = MOJ_Employees.EmpID
INNER JOIN MOJ_Models ON MOJ_Devices.FKModelID = MOJ_Models.ModelID
INNER JOIN MOJ_DeviceType ON MOJ_Models.FKDeviceType = MOJ_DeviceType.TypeID
WHERE not MOJ_Employees.Verified is null
ORDER BY Office, Dept,EmployeeName;

------------------------------
--Point 6 
--الرصيد الحالي من الاجهزة 
--Remaining Items Stock

SELECT         dbo.MOJ_Devices.DeviceName,dbo.MOJ_DeviceType.TypeName,  dbo.MOJ_Devices.SerialNumber, isnull (dbo.MOJ_Devices.AssetTag,'') as ServiceTag, dbo.MOJ_Status.StatusName, dbo.MOJ_Conditions.ConditionName
FROM            dbo.MOJ_Devices INNER JOIN
                         dbo.MOJ_Models ON dbo.MOJ_Devices.FKModelID = dbo.MOJ_Models.ModelID INNER JOIN
                         dbo.MOJ_DeviceType ON dbo.MOJ_Models.FKDeviceType = dbo.MOJ_DeviceType.TypeID INNER JOIN
                         dbo.MOJ_Manufactures ON dbo.MOJ_Models.FKManID = dbo.MOJ_Manufactures.ManID INNER JOIN
                         dbo.MOJ_Status ON dbo.MOJ_Devices.FKStatusID = dbo.MOJ_Status.StatusID INNER JOIN
                         dbo.MOJ_Conditions ON dbo.MOJ_Devices.FKConditionID = dbo.MOJ_Conditions.ConditionID
WHERE        (dbo.MOJ_Devices.FKStatusID = 2 and Verified=1)
ORDER BY dbo.MOJ_Models.ModelName

-------------------------------
--Point 6
-- الاحبار والقطع الاستهلاكية الواردة      
--Purchased Consumables in a period

	--R_GetConsumableItemInfo 1,null,null,null,'01/07/2024','01/27/2024',null,null,null


-----------------------------------
--Point 6
--  الاحبار والقطع الاستهلاكية المصروفة    
--Issued Consumables in a period

	--R_GetConsumableItemInfo 2,null,null,null,'01/07/2024','01/27/2024',null,null,null

--------------------------------------
--Point 6
--  الرصيد الحالي من الاحبار والقطع الاستهلاكية    

--Remaining Consumables Stock
	--R_GetConsumableItemInfo 3,null,null,null,null,null,null,null,null

--------------------------------------


-- Summery Of Stock,Issued,Disposed,Scrapped 

--		GetBasicStoreStockReport

--  Purchase Report Store

-------- R_GetPurchaseInfo------------
GO
/****** Object:  StoredProcedure [dbo].[ReportSummery]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE Proc [dbo].[ReportSummery]
as
-----Verified Stock of items (Instore)
SELECT 
    c.TypeName,  
    d.StatusName,  
    COUNT(*) AS DeviceCount 
FROM MOJ_Devices a 
INNER JOIN MOJ_Models b ON a.FKModelID = b.ModelID 
INNER JOIN MOJ_DeviceType c ON b.FKDeviceType = c.TypeID 
INNER JOIN MOJ_Status d ON a.FKStatusID = d.StatusID 
WHERE a.FKStatusID IN (1)  
AND a.Verified = 1
GROUP BY c.TypeName, d.StatusName 
ORDER BY c.TypeName

-------Verified stock items of specific device types
SELECT 
    c.TypeName,
    'In Stock (Verified)' AS StatusName,
    COUNT(*) AS DeviceCount
FROM MOJ_Devices a
INNER JOIN MOJ_Models b       ON a.FKModelID   = b.ModelID
INNER JOIN MOJ_DeviceType c   ON b.FKDeviceType = c.TypeID
WHERE 
    a.FKStatusID = 1           -- In Store
    AND a.Verified = 1         -- Verified only
    AND c.TypeID IN (8, 59, 7) -- Selected device types
GROUP BY 
    c.TypeName
ORDER BY 
    c.TypeName;

--------------Item Count by Type----------
----This report made for customized reporting---this store procidure not using in application


select TypeName  ,DeviceName,  count (*) DeviceCount from MOJ_Devices a 
inner join  MOJ_Models  b  on a.FKModelID = b.ModelID 
inner join MOJ_DeviceType c on b.FKDeviceType =c.TypeID 
where a.FKStatusID in (1,2,3,4)
group by DeviceName , TypeName 
order by TypeName, DeviceName
------------------Type Count- All status
SELECT 
    c.TypeName,  
    d.StatusName,  
    COUNT(*) AS DeviceCount 
FROM MOJ_Devices a 
INNER JOIN MOJ_Models b ON a.FKModelID = b.ModelID 
INNER JOIN MOJ_DeviceType c ON b.FKDeviceType = c.TypeID 
INNER JOIN MOJ_Status d ON a.FKStatusID = d.StatusID 
WHERE a.FKStatusID IN (1,2,3,4) 
GROUP BY c.TypeName, d.StatusName 
ORDER BY c.TypeName;
---------------Item Count By Type and Status----------
select TypeName  ,DeviceName,d.StatusName ,  count (*) DeviceCount from MOJ_Devices a 
inner join  MOJ_Models  b  on a.FKModelID = b.ModelID 
inner join MOJ_DeviceType c on b.FKDeviceType =c.TypeID 
inner join MOJ_Status d on a.FKStatusID =d.StatusID 
where a.FKStatusID in (1,2,3,4)
group by DeviceName , TypeName , d.StatusName 
order by TypeName , DeviceName
--------------------- Merged Report-----Stock
SELECT 
    c.TypeName,
    a.DeviceName,
    SUM(CASE WHEN a.FKStatusID = 1 THEN 1 ELSE 0 END) AS StockInStore,
    SUM(CASE WHEN a.FKStatusID = 2 THEN 1 ELSE 0 END) AS IssuedQty,
    SUM(CASE WHEN a.FKStatusID = 3 THEN 1 ELSE 0 END) AS DesposedQty,
    SUM(CASE WHEN a.FKStatusID = 4 THEN 1 ELSE 0 END) AS ScrappedQty
FROM 
    MOJ_Devices a
INNER JOIN 
    MOJ_Models b ON a.FKModelID = b.ModelID
INNER JOIN 
    MOJ_DeviceType c ON b.FKDeviceType = c.TypeID
INNER JOIN 
    MOJ_Status d ON a.FKStatusID = d.StatusID
WHERE 
    a.FKStatusID IN (1, 2, 3, 4)
GROUP BY 
    c.TypeName, a.DeviceName
ORDER BY 
    c.TypeName, a.DeviceName;

--- Sum Of Device types in Use and in stock
SELECT 
    TypeName,
    'In use & In Stock' AS StatusName,
    COUNT(*) AS DeviceCount
FROM 
    MOJ_Devices a
INNER JOIN 
    MOJ_Models b ON a.FKModelID = b.ModelID
INNER JOIN 
    MOJ_DeviceType c ON b.FKDeviceType = c.TypeID
WHERE 
    a.FKStatusID IN (1, 2)
GROUP BY 
    TypeName
ORDER BY 
    TypeName;
---- Summery of Issued Laptops/Device types by Departements-------
SELECT 
    e.Dept,
    c.TypeName,
    d.StatusName,
    COUNT(*) AS DeviceCount
FROM MOJ_Devices a
INNER JOIN MOJ_Models b       ON a.FKModelID   = b.ModelID
INNER JOIN MOJ_DeviceType c   ON b.FKDeviceType = c.TypeID
INNER JOIN MOJ_Status d       ON a.FKStatusID   = d.StatusID
INNER JOIN MOJ_Employees e     ON a.FKEmpID      = e.EmpID
WHERE 
    a.FKStatusID = 2     -- Issued
    AND c.TypeID = 8     -- Laptop
GROUP BY 
    e.Dept,
    c.TypeName,
    d.StatusName
ORDER BY 
    DeviceCount DESC;
-------------Purchase Report----------

--R_GetStorePurchaseData null,null,'01/01/2025','06/05/2025',null,null

------------ Total Usage of specific device type in a year or time period--------------
SELECT 
    COUNT(*) AS TotalCount
FROM dbo.MOJ_Models M
INNER JOIN dbo.MOJ_DeviceType DT 
    ON M.FKDeviceType = DT.TypeID
INNER JOIN dbo.MOJ_Devices D 
    ON M.ModelID = D.FKModelID
INNER JOIN dbo.MOJ_DeviceMovementDetails MD 
    ON D.DeviceID = MD.FKDeviceID
INNER JOIN dbo.MOJ_DeviceMovementMaster MM 
    ON MD.FKMovementMasterID = MM.MovementMasterID
INNER JOIN dbo.MOJ_MovementTypes MT 
    ON MM.FKMovementTypeID = MT.MovementTypeID
WHERE 
    YEAR(MM.MovementDate) = 2025--in 2025
    AND DT.TypeID = 15 -- HP - EliteOne 870 G9 All in one
    AND MT.MovementTypeID = 1;-- Issued
--------------
GO
/****** Object:  StoredProcedure [dbo].[ShowConsumables]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create proc [dbo].[ShowConsumables]
as 
SELECT        dbo.MOJ_Manufactures.ManName + ' - ' + dbo.MOJ_Models.ModelName AS ModelName, dbo.MOJ_ConsumableModel.ModelName
FROM            dbo.MOJ_Models INNER JOIN
                         dbo.MOJ_ConsumableModel ON dbo.MOJ_Models.ModelID = dbo.MOJ_ConsumableModel.FKParantModelID INNER JOIN
                         dbo.MOJ_Manufactures ON dbo.MOJ_Models.FKManID = dbo.MOJ_Manufactures.ManID AND dbo.MOJ_ConsumableModel.FKManID = dbo.MOJ_Manufactures.ManID
GO
/****** Object:  StoredProcedure [dbo].[SyncEmployees]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROCEDURE [dbo].[SyncEmployees]
AS
BEGIN
    -- Insert new employees
    INSERT INTO [dbo].[MOJ_Employees]
SELECT 
    B.[FullNameAr],
    LTRIM(RTRIM(B.[FullNameEn])) AS EmpNameEng,
    B.[QID],
    LTRIM(RTRIM(B.[JobNumber])),
    B.[jobnamear],
    B.[DepartmentNameAr],
    B.[SectionNameAr],
    'Khaleej',
    NULL,
    NULL,
    NULL,
    NULL,
    B.[MobileNumber],
    B.[Email],
    0,
    'Active',
    1
FROM [TMS]..[MOJ_STORE_Employees] B
WHERE B.QID IS NOT NULL
AND NOT EXISTS (
    SELECT 1
    FROM [dbo].[MOJ_Employees] A
    WHERE A.IDNO = B.QID
);

    -- Update existing employees
    UPDATE A
    SET 
        EmpNameEng = LTRIM(RTRIM(
            REPLACE(REPLACE(REPLACE(B.[FullNameEn], '    ', ' '), '   ', ' '), '  ', ' ')
        )),
        EmpNameAr = B.[FullNameAr],
        JobNo = LTRIM(RTRIM(B.[JobNumber])),
        JobTitle = B.[jobnamear],
        Dept = B.[DepartmentNameAr],
        MobileNo = CASE WHEN B.MobileNumber IS NULL OR B.MobileNumber = '' THEN A.MobileNo ELSE B.MobileNumber END,
        Section = B.[SectionNameAr],
        Email = CASE WHEN B.Email IS NULL OR B.Email = '' THEN A.Email ELSE B.Email END,
        EmpStatus = CASE WHEN ISNULL(C.IsActive,1)=1 THEN 'Active' ELSE 'Withdrawn' END
    FROM MOJ_Employees A
    INNER JOIN [TMS]..[MOJ_STORE_Employees] B ON A.IDNO = B.[QID]
    LEFT JOIN [TMS]..[Employees] C ON A.IDNO = C.[filenumber];
END
GO
/****** Object:  StoredProcedure [dbo].[UpdateAIOSSD]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROC [dbo].[UpdateAIOSSD]
@SerialNumber as nvarchar(500) 
as
UPDATE [MOJ_Devices]
   SET FKModelID =2226, DeviceName ='Dell - 7440 AIO SSD'

   where SerialNumber=@SerialNumber 

   
 
 
GO
/****** Object:  StoredProcedure [dbo].[UpdateAssetTag]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE proc [dbo].[UpdateAssetTag] as

update MOJ_Devices set
 AssetTag=UPPER(B.[Tag] )
 
from MOJ_Devices A 
inner join [dbo].barcode B On A.SerialNumber =B.[SerialNumber] or a.SerialNumber=b.MAC
GO
/****** Object:  StoredProcedure [dbo].[UpdateConsuamblePrice]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROC [dbo].[UpdateConsuamblePrice]

@ModelID as int,
@Price as int

as
UPDATE MOJ_ConsumableModel
   SET  Price = @Price
   where ModelID=@ModelID
 
 

GO
/****** Object:  StoredProcedure [dbo].[UpdateConsumableLocation]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROC [dbo].[UpdateConsumableLocation]

@ModelID as int,
@Rack as nvarchar(50)

as
UPDATE MOJ_ConsumableModel
   SET  Location = @Rack
   where ModelID=@ModelID
GO
/****** Object:  StoredProcedure [dbo].[UpdateConsumableTransactionMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[UpdateConsumableTransactionMaster]
 
           @TicketNo nvarchar(100),
           @FKUpdatedBy int,
           @FKStaffID int,
           @IssueDate datetime,
           @FKBuildingID int,
           @Remarks nvarchar(max),
           @FKStoreID int=null,
		   @MasterID bigint,
		   @FKEmpID int =null
AS
UPDATE  [MOJ_ConsumableIssueMaster] set
            
            [TicketNo]=@TicketNo
           ,[FKUpdatedBy]=@FKUpdatedBy
           ,[FKStaffID]=@FKStaffID
           ,[IssueDate]=@IssueDate
           ,[FKBuildingID]=@FKBuildingID
           ,[Remarks]=@Remarks
           ,[FKStoreID]=@FKStoreID
		   ,[FKEmpID]=@FKEmpID

  where [IssueMasterID]=@MasterID




GO
/****** Object:  StoredProcedure [dbo].[UpdateContractType]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


Create PROC [dbo].[UpdateContractType]

@ModelID as int,
@ContractType as nvarchar(50)

as
UPDATE MOJ_ConsumableModel
   SET  ContractType = @ContractType
   where ModelID=@ModelID
 
 
GO
/****** Object:  StoredProcedure [dbo].[UpdateCustodian]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE PROC [dbo].[UpdateCustodian]
@FKEmpID as int	=null,
@MasterID as bigint
AS



UPDATE [MOJ_Devices]
   SET  FKEmpID = @FKEmpID
 
 --WHERE DeviceID in (select FKDeviceID from MOJ_DeviceMovementDetails where FKMovementMasterID=@MasterID)
 WHERE DeviceID in (  select FKDeviceID from MOJ_DeviceMovementDetails MD   where FKMovementMasterID=@MasterID AND   (select COUNT(MovementDetailsID ) from MOJ_DeviceMovementDetails x where x.FKDeviceID = MD.FKDeviceID AND x.MovementDetailsID > MD.MovementDetailsID ) = 0)

GO
/****** Object:  StoredProcedure [dbo].[UpdateDeviceNote]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create PROC [dbo].[UpdateDeviceNote]

@DeviceID as bigint,
@Note as nvarchar(500)

as
UPDATE MOJ_Devices
   SET  Note = @Note
   where DeviceID=@DeviceID
 
 

GO
/****** Object:  StoredProcedure [dbo].[UpdateDeviceStatus]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[UpdateDeviceStatus]
@DeviceID as int,
@TransType as bigint,
@FKEmpID as int

AS
Declare @StatusID as int
declare @ConditionID as int=1

If (@TransType =1)
begin
set @StatusID = 2
set @ConditionID=1
end
else if (@TransType =2)
set @StatusID=1
else if (@TransType = 3)
begin
Set @StatusID = 3
set @ConditionID=2
end
else if (@TransType=4)
begin 
Set @StatusID = 4
set @ConditionID=2
end
else  if (@TransType=4)
begin
set @StatusID=5
set @ConditionID=2
end
else 
begin
set @StatusID=@TransType
set @ConditionID=2

end
if (@TransType <> 1)
set @FKEmpID=null


UPDATE [MOJ_Devices]
   SET [FKStatusID] = @StatusID,
   FKEmpID = case when @FKEmpID =0 then null else @FKEmpID end ,FKConditionID=@ConditionID,Verified=1
   
 WHERE DeviceID = @DeviceID




GO
/****** Object:  StoredProcedure [dbo].[UpdateEmploye]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[UpdateEmploye]
@empID int,			
@EmpNameAr nvarchar(200),
@EmpNameEng nvarchar(200),
@IdNo nvarchar(100),
@JobNo nvarchar(50),
@JobTitle nvarchar(100),
@Dept nvarchar(100),
@Section nvarchar(100),
@Location nvarchar(100),
@FloorNo nvarchar(100),
@RoomNo nvarchar(100),
@TelNo nvarchar(100),
@Note nvarchar(200),
@MobileNo nvarchar(200),
@Email nvarchar(200),
@EmpStatus nvarchar(100),
@FKCatId int
		
			
as
update [dbo].[MOJ_Employees]
set
		   [EmpNameAr]=@EmpNameAr,
			[EmpNameEng]=@EmpNameEng,
			[IdNo]=@IdNo,
			[JobNo]=@JobNo,
			[JobTitle]=@JobTitle,
			[Dept]=@Dept,
			[Section]=@Section,
			[Location]=@Location,
			[FloorNo]=@FloorNo,
			[RoomNo]=@RoomNo,
			[TelNo]=@TelNo,
			[Note]=@Note,
			[MobileNo]=@MobileNo,
			[Email]=@Email,
			[EmpStatus]=@EmpStatus,
			[FKCatId]=@FKCatId

		where EmpID=@EmpID





GO
/****** Object:  StoredProcedure [dbo].[UpdateFollowup]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
create PROC [dbo].[UpdateFollowup]

	@FollowUpID as int,
    @Subject nvarchar(100),
    @SubType nvarchar(50)= NULL,
    @Priority nvarchar(50)= NULL,
    @DueDate date= NULL,
    @Reminder datetime= NULL,
    @DeadLine date= NULL,
    @Status nvarchar(50)= NULL,
    @Note nvarchar(50) =NULL
	
AS
UPDATE MOJ_FollowUp SET
   [Subject]=@Subject
   ,[SubType] =@SubType
   ,[Priority] =@Priority
   ,[DueDate] =@DueDate
   ,[Reminder] =@Reminder
  ,[DeadLine]=@DeadLine
   ,[Status]=@Status
  ,[Note] =@Note  
      
   where [FollowUpID]=@FollowUpID
 
GO
/****** Object:  StoredProcedure [dbo].[UpdateItemCode]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[UpdateItemCode]
@AssetTag as nvarchar(100),
@SerialNumber as nvarchar(500)
as
UPDATE [MOJ_Devices]
   SET  AssetTag = @AssetTag
   where SerialNumber=@SerialNumber
 
 
GO
/****** Object:  StoredProcedure [dbo].[UpdatePassword]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO


CREATE proc [dbo].[UpdatePassword]

@StaffID as int,
@Password as nvarchar(100)
AS
UPDATE [MOJ_Staffs]
   SET [Password] = @Password
 WHERE StaffID = @StaffID


GO
/****** Object:  StoredProcedure [dbo].[UpdatePRDetail]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[UpdatePRDetail]
    @RequestItemID BIGINT,
    @CategoryID INT,
    @ItemID INT,
    @RequestedQty INT,
    @Price DECIMAL(18,0)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE MOJ_PurchaseRequestItems
    SET CategoryID = @CategoryID,
        ItemID = @ItemID,
        RequestedQty = @RequestedQty,
        Price = @Price
    WHERE RequestItemID = @RequestItemID;
END
GO
/****** Object:  StoredProcedure [dbo].[UpdatePRHeader]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
Create PROCEDURE [dbo].[UpdatePRHeader]
    @RequestID BIGINT,
    @Purpose NVARCHAR(50),
    @Dept NVARCHAR(200),
    @Note NVARCHAR(100)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE MOJ_PurchaseRequests
    SET Purpose = @Purpose,
        Dept = @Dept,
        Note = @Note
    WHERE RequestID = @RequestID;
END
GO
/****** Object:  StoredProcedure [dbo].[UpdatePurchaseMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[UpdatePurchaseMaster]

    @BatchNo bigint  NULL,
	@FKUpdatedBy int NULL,
	@PurchaseDate datetime NULL,
	@FKStoreID int NULL,
	@FKVendorID int NULL,
	@DeliveryNote nvarchar(50) NULL,
	@WarrantyPeriod int NULL,
	@Remarks nvarchar(max) NULL,
	@PONumber nvarchar(50)
	
AS
UPDATE MOJ_PurchaseMaster SET
   [FKUpdatedBy]=FKUpdatedBy
   ,[PurchaseDate] =@PurchaseDate
   ,[FKStoreID] =@FKStoreID
   ,[FKVendorID] =@FKVendorID
   ,[DeliveryNote] =@DeliveryNote
  ,[WarrantyPeriod]=@WarrantyPeriod
   ,[Remarks]=@Remarks
   ,[PONumber]=@PONumber
   where [BatchNo]=@BatchNo
 
GO
/****** Object:  StoredProcedure [dbo].[UpdatePurchaseOrder]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[UpdatePurchaseOrder]
    @POID int,
    @FKRequestID int,
    @SupplierID int,
    @PODate date,
    @PONumber nvarchar(50),
    @ExpectedDeliveryDate date,
	@Status nvarchar(50),
	@TotalAmount decimal,
    @Remarks nvarchar(50)
AS
BEGIN
    UPDATE MOJ_PurchaseOrders
    SET
        FKRequestID = @FKRequestID,
        SupplierID = @SupplierID,
        PODate = @PODate,
        PONumber = @PONumber,
        ExpectedDeliveryDate = @ExpectedDeliveryDate,
		Status=@Status,
		totalamount=@TotalAmount,
        Remarks = @Remarks
    WHERE POID = @POID
END
GO
/****** Object:  StoredProcedure [dbo].[UpdatePurchaseRequest]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROCEDURE [dbo].[UpdatePurchaseRequest]
    @RequestID INT,
    @RequestNo NVARCHAR(50),
    @RequestDate DATE,
    @RequestedBy INT,
    @Purpose NVARCHAR(200),
    @Dept NVARCHAR(100),
    @Note NVARCHAR(500)
AS
BEGIN
    SET NOCOUNT ON;

    UPDATE MOJ_PurchaseRequests
    SET RequestNo   = @RequestNo,
        RequestDate = @RequestDate,
        RequestedBy = @RequestedBy,
        Purpose     = @Purpose,
        Dept        = @Dept,
        Note        = @Note
    WHERE RequestID = @RequestID;
END
GO
/****** Object:  StoredProcedure [dbo].[UpdateSerialNumber]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

create PROC [dbo].[UpdateSerialNumber]

@OldSerialNumber as nvarchar(500),
@NewSerialNumber as nvarchar(500)

as
UPDATE [MOJ_Devices]
   SET  SerialNumber = @NewSerialNumber
   where SerialNumber=@OldSerialNumber
 
 

GO
/****** Object:  StoredProcedure [dbo].[UpdateStore]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE PROC [dbo].[UpdateStore]
@FKStoreID as int=null,
@FKConditionID as int=null,
@Note as nvarchar(100),
@Keyword as nvarchar(500)
as
UPDATE [MOJ_Devices]
   SET  FKStoreID = case when @FKStoreID is not null then @FKStoreID else FKStoreID end,FKConditionID=case when @FKConditionID is not null then @FKConditionID else FKConditionID end,note=case when @Note is not null then @Note else Note end
   where (DeviceName=@Keyword or cast (BatchNo as nvarchar(50)) =@Keyword or SerialNumber=@Keyword) and FKStatusID=1 
 
 

 
-- exec UpdateStore 10,null,'419'
GO
/****** Object:  StoredProcedure [dbo].[UpdateTransactionMaster]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

CREATE proc [dbo].[UpdateTransactionMaster]
@FKMovementTypeID int,
           @TicketNo nvarchar(100),
           @FKUpdatedBy int,
           @FKStaffID int,
           @MovementDate datetime,
           @FKBuildingID int,
           @Remarks nvarchar(max),
           @FKStoreID int=null,
		   @MasterID bigint,
		   @FKEmpID int =null,
           @PurposeID int=null
AS
UPDATE  [MOJ_DeviceMovementMaster] set
           [FKMovementTypeID]=@FKMovementTypeID
           ,[TicketNo]=@TicketNo
           ,[FKUpdatedBy]=@FKUpdatedBy
           ,[FKStaffID]=@FKStaffID
           ,[MovementDate]=@MovementDate
           ,[FKBuildingID]=@FKBuildingID
           ,[Remarks]=@Remarks
           ,[FKStoreID]=@FKStoreID
		   ,[FKEmpID]=@FKEmpID
           ,[PurposeID]=@PurposeID
  where [MovementMasterID]=@MasterID



GO
/****** Object:  StoredProcedure [dbo].[UpdateVerification]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[UpdateVerification]
    @DeviceID INT,
    @Verified BIT,
    @LastLocation NVARCHAR(50)
AS
BEGIN
    IF @Verified = 1
    BEGIN
        UPDATE [MOJ_Devices]
        SET Verified = @Verified,
            LastLocation = @LastLocation
        WHERE DeviceID = @DeviceID
    END
    ELSE
    BEGIN
        UPDATE [MOJ_Devices]
        SET Verified = @Verified
        WHERE DeviceID = @DeviceID
    END
END
GO
/****** Object:  StoredProcedure [dbo].[UpdateWatchListNote]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create PROC [dbo].[UpdateWatchListNote]

@EmpWatchID as bigint,
@Note as nvarchar(500)

as
UPDATE [MOJ_EmpWatchList]
   SET  Note = @Note
   where EmpWatchID=@EmpWatchID
 
 

GO
/****** Object:  StoredProcedure [dbo].[VerifyData]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO
CREATE PROC [dbo].[VerifyData]
    @EmpID INT,
    @Value BIT,
    @LastLocation NVARCHAR(50),
    @exclude NVARCHAR(50)
AS
BEGIN
    -- Always update the employee verification status
    UPDATE MOJ_Employees
    SET Verified = @Value
    WHERE EmpID = @EmpID

    -- Conditionally update device verification and LastLocation only when @Value = 1
    IF @Value = 1
    BEGIN
        UPDATE MOJ_Devices
        SET Verified = @Value,
            LastLocation = @LastLocation
        WHERE FKEmpID = @EmpID
          AND (@exclude = '' OR DeviceID NOT IN (SELECT value FROM fnSplit(@exclude, ',')))
    END
    ELSE
    BEGIN
        -- If @Value is 0, update only the Verified field
        UPDATE MOJ_Devices
        SET Verified = @Value
        WHERE FKEmpID = @EmpID
          AND (@exclude = '' OR DeviceID NOT IN (SELECT value FROM fnSplit(@exclude, ',')))
    END
END
GO
/****** Object:  StoredProcedure [dbo].[VerifyStoreData]    Script Date: 24-Dec-26 2:00:26 PM ******/
SET ANSI_NULLS ON
GO
SET QUOTED_IDENTIFIER ON
GO

Create proc [dbo].[VerifyStoreData]
@DeviceID int,
@Value bit
as

 
update MOJ_Devices set Verified=@Value where DeviceID=@DeviceID
GO