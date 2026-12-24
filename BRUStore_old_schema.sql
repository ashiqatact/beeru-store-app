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
