import { application } from "controllers/application"
import { eagerLoadControllersFrom } from "@hotwired/stimulus-loading"

eagerLoadControllersFrom("controllers", application)

import MembershipTypeController from "controllers/membership_type_controller"
application.register("membership-type", MembershipTypeController)

import TreeZoomController from "controllers/tree_zoom_controller"
application.register("tree-zoom", TreeZoomController)

import ShareMenuController from "controllers/share_menu_controller"
application.register("share-menu", ShareMenuController)