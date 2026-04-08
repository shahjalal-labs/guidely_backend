## 🧪 checklistEndGoal.api.hurl

```bash
# create checklist / endgoals
POST {{port6011}}/checklist-end-goals/create
Authorization: {{ashsrahim}}
#Authorization: {{ashsrasu}}
Content-Type: application/json

{
 "title":"Morality, ethics teach to my son",
 "description": "Study 8 am to 11 am before going to school. And ready for submission.",
 "type": "CHECKLIST"
}


# get my checklist/ endgoals

GET  {{port6011}}/checklist-end-goals/my?type=ENDGOALS&page=1&limit=10&sortBy=title&sortOrder=asc
Authorization: {{ashRaisa}}
#Authorization: {{ashsrahim}}


# get mentee progress count

GET  {{port6011}}/checklist-end-goals/progress
#Authorization: {{ashRaisa}}
Authorization: {{ashsrahim}}



# get user all checklist/ endgoals


GET  {{port6011}}/checklist-end-goals/694a254aad128cabeaf7412f?type=ENDGOALS&page=1&limit=10&sortBy=title&sortOrder=asc
#Authorization: {{ashRaisa}}
Authorization: {{ashsrahim}}



# get
GET  {{port6011}}/checklist-end-goals?type=CHECKLIST&page=1&limit=10&sortBy=title&sortOrder=asc
Authorization: {{ashRaisa}}



# update checklist
PATCH  {{port6011}}/checklist-end-goals/status
Authorization: {{ashsrahim}}
#/Authorization: {{ashRaisa}}

Content-Type: application/json

{
 "checklistId": "6953996326ae93e4654f0a39",
 "status": "COMPLETE",
 "title": "Read 4 h",
 "description":"Study 4h at night",
 "type": "CHECKLIST"
}


# delete
DELETE  {{port6011}}/checklist-end-goals/694fa0aa8a0113dcfa949157

#Authorization: {{ashsrahim}}
Authorization: {{ashRaisa}}


# eet checklist endgoal by id
GET  {{port6011}}/checklist-end-goals/details/695e8298a06df40ba65b0ecf

#Authorization: {{ashsrahim}}
Authorization: {{ashRaisa}}
```

## 📝 checklistEndGoal.validation.ts

```ts
import { ChecklistEndGoalType, Status } from "@prisma/client";
import { z } from "zod";

//w: (start)╭──────────── createChecklistEndGoals ────────────╮
const createChecklistEndGoalsSchema = z
  .object({
    type: z.nativeEnum(ChecklistEndGoalType),
    title: z.string().min(4),
    description: z.string().min(10),
  })
  .strict();
export type TCreateChecklistEndGoals = z.infer<
  typeof createChecklistEndGoalsSchema
>;
//w: (end)  ╰──────────── createChecklistEndGoals ────────────╯

//w: (start)╭──────────── updateChecklistEndGoals ────────────╮
const updateChecklistEndGoalsSchema = z
  .object({
    status: z.nativeEnum(Status),
    checklistId: z.string().min(24),
    title: z.string().min(4).optional(),
    description: z.string().min(10).optional(),
    type: z.nativeEnum(ChecklistEndGoalType),
  })
  .strict();
//w: (end)  ╰──────────── updateChecklistEndGoals ────────────╯

export type TChangeChecklistStatusSchema = z.infer<
  typeof updateChecklistEndGoalsSchema
>;

const deleteChecklistEndGoalsSchema = z.object({});

export const ChecklistEndGoalsValidation = {
  createChecklistEndGoalsSchema,
  updateChecklistEndGoalsSchema,
  deleteChecklistEndGoalsSchema,
};
```

## 🛠️ checklistEndGoal.service.ts

```ts
import { Prisma } from "@prisma/client";
import { IPaginationOptions } from "../../../interfaces/paginations";
import prisma from "../../../shared/prisma";
import { paginationHelper } from "../../../shared/paginationHelper";
import {
  TChangeChecklistStatusSchema,
  TCreateChecklistEndGoals,
} from "./checklistEndGoal.validation";
import ApiError from "../../../errors/ApiErrors";
import httpStatus from "http-status";

//w: (start)╭──────────── createChecklistEndGoals ────────────╮
const createChecklistEndGoals = async (
  userId: string,
  payload: TCreateChecklistEndGoals,
) => {
  await prisma.checklistEndGoal.create({
    data: {
      userId,
      ...payload,
    },
  });

  if (payload.type === "CHECKLIST") {
    await prisma.user.update({
      where: {
        id: userId,
      },
      data: {
        checklistUpdateTracker: new Date(),
      },
    });
  }

  return;
};
//w: (end)  ╰──────────── createChecklistEndGoals ────────────╯

//w: (start)╭──────────── getAllChecklistOrEndGoals ────────────╮
const getAllChecklistOrEndGoals = async (
  userId: string,
  paginations: IPaginationOptions,
  filter: { type?: "CHECKLIST" | "ENDGOALS" },
) => {
  const { page, limit, skip } =
    paginationHelper.calcalutePagination(paginations);

  const whereClause: Prisma.ChecklistEndGoalWhereInput = {
    userId,
    ...(filter.type && { type: filter.type }),
  };

  const [data, total] = await Promise.all([
    prisma.checklistEndGoal.findMany({
      where: whereClause,
      skip,
      take: limit,
      // sort with createdAt:desc same  as id desc
      orderBy: { id: "desc" },
    }),
    prisma.checklistEndGoal.count({ where: whereClause }),
  ]);

  return {
    meta: {
      page,
      limit,
      total,
      totalPages: Math.ceil(total / limit),
    },
    data,
  };
};

//w: (end)  ╰──────────── getAllChecklistOrEndGoals ────────────╯

//w: (start)╭──────────── getMenteeProgressCount ────────────╮
const getMenteeProgressCount = async (userId: string) => {
  const [totalChecklist, completedChecklist] = await Promise.all([
    prisma.checklistEndGoal.count({
      where: { userId, type: "CHECKLIST" },
    }),
    prisma.checklistEndGoal.count({
      where: {
        userId,
        type: "CHECKLIST",
        status: "COMPLETE",
      },
    }),
  ]);

  let progress = {
    progressPercentage: "0.0",
  };

  let rawPercentage =
    totalChecklist > 0 ? (completedChecklist / totalChecklist) * 100 : 0;

  if (rawPercentage > 100) {
    rawPercentage = 100;
  }

  progress.progressPercentage = rawPercentage.toFixed(1);

  return {
    progress,
  };
};
//w: (end)  ╰──────────── getMenteeProgressCount ────────────╯

//w: (start)╭──────────── updateChecklistEndGoals ────────────╮
const updateChecklistEndGoals = async (
  userId: string,
  payload: TChangeChecklistStatusSchema,
) => {
  if (payload.type === "ENDGOALS" && payload.status) {
    throw new ApiError(
      httpStatus.BAD_REQUEST,
      "Endgoals have not status to change",
    );
  }
  const checklist = await prisma.checklistEndGoal.findUnique({
    where: {
      id: payload.checklistId,
    },
  });
  if (!checklist) {
    throw new ApiError(httpStatus.NOT_FOUND, "Checklist not found");
  }

  if (checklist?.userId !== userId) {
    throw new ApiError(
      httpStatus.BAD_REQUEST,
      "You can't change ohter's checklist.",
    );
  }

  await prisma.checklistEndGoal.update({
    where: {
      id: payload.checklistId,
    },
    data: {
      status: payload.status,
      description: payload.description,
      title: payload.title,
    },
  });

  //in mentorprogress, view checklists are sorting with user checklistUpdateTracker field so it's updating when user update checklist
  if (payload.type === "CHECKLIST") {
    await prisma.user.update({
      where: {
        id: userId,
      },
      data: {
        checklistUpdateTracker: new Date(),
      },
    });
  }
};
//w: (end)  ╰──────────── updateChecklistEndGoals ────────────╯

//w: (start)╭──────────── deleteChecklistEndGoals ────────────╮
const deleteChecklistEndGoals = async (
  userId: string,
  checklistEndGoalId: string,
) => {
  const checklist = await prisma.checklistEndGoal.findUnique({
    where: {
      id: checklistEndGoalId,
    },
  });
  if (!checklist) {
    throw new ApiError(httpStatus.NOT_FOUND, "Checklist not found");
  }

  if (checklist?.userId !== userId) {
    throw new ApiError(
      httpStatus.FORBIDDEN,
      "You can't delete ohter's checklist or end goals.",
    );
  }

  await prisma.checklistEndGoal.delete({
    where: {
      id: checklistEndGoalId,
    },
  });
  return null;
};
//w: (end)  ╰──────────── deleteChecklistEndGoals ────────────╯

//w: (start)╭──────────── getChecklistEndGoalById ────────────╮
const getChecklistEndGoalById = async (id: string) => {
  const result = await prisma.checklistEndGoal.findUnique({
    where: {
      id,
    },
    include: {
      user: {
        select: {
          id: true,
          fullname: true,
          profile: {
            select: {
              profileImage: true,
              profession: true,
            },
          },
        },
      },
    },
  });

  if (!result) {
    throw new ApiError(httpStatus.NOT_FOUND, "ChecklistEndgoal not found");
  }
  return result;
};
//w: (end)  ╰──────────── getChecklistEndGoalById ────────────╯

export const ChecklistEndGoalsService = {
  createChecklistEndGoals,
  getAllChecklistOrEndGoals,
  updateChecklistEndGoals,
  deleteChecklistEndGoals,
  getChecklistEndGoalById,
  getMenteeProgressCount,
};
```

## 🎮 checklistEndGoal.controller.ts

```ts
import httpStatus from "http-status";
import catchAsync from "../../../shared/catchAsync";
import sendResponse from "../../../shared/sendResponse";
import { ChecklistEndGoalsService } from "./checklistEndGoal.service";
import { pick } from "../../../shared/pick";
import { paginationOptions } from "../../../shared/paginationHelper";

//w: (start)╭──────────── createChecklistEndGoals ────────────╮
const createChecklistEndGoals = catchAsync(async (req, res) => {
  const { id } = req.user;
  await ChecklistEndGoalsService.createChecklistEndGoals(id, req.body);

  const { type } = req.body;
  sendResponse(res, {
    statusCode: httpStatus.CREATED,
    success: true,
    message: `${type} created successfully`,
    data: null,
  });
});
//w: (end)  ╰──────────── createChecklistEndGoals ────────────╯

//w: (start)╭──────────── getAllChecklistOrEndGoals ────────────╮
const getAllChecklistOrEndGoals = catchAsync(async (req, res) => {
  const pickedPagination = pick(req.query, paginationOptions);

  const pickedFilter = pick(req.query, ["type"]);

  const { id } = req.params;
  const result = await ChecklistEndGoalsService.getAllChecklistOrEndGoals(
    id,
    pickedPagination,
    pickedFilter,
  );

  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: ` fetched successfully`,
    data: result,
  });
});
//w: (end)  ╰──────────── getAllChecklistOrEndGoals ────────────╯

//w: (start)╭──────────── getMyChecklistOrEndGoals ────────────╮
const getMyChecklistOrEndGoals = catchAsync(async (req, res) => {
  const pickedPagination = pick(req.query, paginationOptions);

  const pickedFilter = pick(req.query, ["type"]);

  const { id: userId } = req.user;
  const result = await ChecklistEndGoalsService.getAllChecklistOrEndGoals(
    userId,
    pickedPagination,
    pickedFilter,
  );

  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: ` fetched successfully`,
    data: result,
  });
});
//w: (end)  ╰──────────── getMyChecklistOrEndGoals ────────────╯

//w: (start)╭──────────── getMenteeProgressCount ────────────╮
const getMenteeProgressCount = catchAsync(async (req, res) => {
  const { id: userId } = req.user;
  const result = await ChecklistEndGoalsService.getMenteeProgressCount(userId);

  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: ` fetched successfully`,
    data: result,
  });
});
//w: (end)  ╰──────────── getMenteeProgressCount ────────────╯

//w: (start)╭──────────── updateChecklistEndGoals ────────────╮
const updateChecklistEndGoals = catchAsync(async (req, res) => {
  const { id } = req.user;

  await ChecklistEndGoalsService.updateChecklistEndGoals(id, req.body);
  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: "Checklist updated successfully",
    data: null,
  });
});
//w: (end)  ╰──────────── updateChecklistEndGoals ────────────╯

//w: (start)╭──────────── deleteChecklistEndGoals ────────────╮
const deleteChecklistEndGoals = catchAsync(async (req, res) => {
  const { id } = req.user;

  const checklistEndGoalsId = req.params.id;
  await ChecklistEndGoalsService.deleteChecklistEndGoals(
    id,
    checklistEndGoalsId,
  );

  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: "End goals / checklist deleted successfully",
    data: null,
  });
});
//w: (end)  ╰──────────── deleteChecklistEndGoals ────────────╯

//w: (start)╭──────────── getChecklistEndGoalById ────────────╮
const getChecklistEndGoalById = catchAsync(async (req, res) => {
  const checklistEndGoalsId = req.params.id;
  const result =
    await ChecklistEndGoalsService.getChecklistEndGoalById(checklistEndGoalsId);

  sendResponse(res, {
    statusCode: httpStatus.OK,
    success: true,
    message: "End goals / checklist deleted successfully",
    data: result,
  });
});
//w: (end)  ╰──────────── getChecklistEndGoalById ────────────╯

export const ChecklistEndGoalsController = {
  createChecklistEndGoals,
  getAllChecklistOrEndGoals,
  updateChecklistEndGoals,
  deleteChecklistEndGoals,
  getChecklistEndGoalById,
  getMyChecklistOrEndGoals,
  getMenteeProgressCount,
};
```

## 🔧 checklistEndGoal.routes.ts

```ts
import { Router } from "express";
import auth from "../../middlewares/auth";
import { profileGuard } from "../../middlewares/profile";
import config, { ENV } from "../../../config";
import { ChecklistEndGoalsController } from "./checklistEndGoal.controller";
import validateRequest from "../../middlewares/validateRequest";
import { ChecklistEndGoalsValidation } from "./checklistEndGoal.validation";

const router = Router();

router.use(auth());

if (config.env === ENV.DEVELOPMENT) {
  router.use(profileGuard());
}

router.get("/my", ChecklistEndGoalsController.getMyChecklistOrEndGoals);

router.get("/progress", ChecklistEndGoalsController.getMenteeProgressCount);

router.get("/:id", ChecklistEndGoalsController.getAllChecklistOrEndGoals);

router.post(
  "/create",
  validateRequest(ChecklistEndGoalsValidation.createChecklistEndGoalsSchema),
  ChecklistEndGoalsController.createChecklistEndGoals,
);

router.patch(
  "/status",
  validateRequest(ChecklistEndGoalsValidation.updateChecklistEndGoalsSchema),
  ChecklistEndGoalsController.updateChecklistEndGoals,
);

router.delete("/:id", ChecklistEndGoalsController.deleteChecklistEndGoals);

router.get("/details/:id", ChecklistEndGoalsController.getChecklistEndGoalById);

export const ChecklistEndGoalsRoutes = router;
```
