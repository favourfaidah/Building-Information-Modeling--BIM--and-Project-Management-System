import { describe, it, expect, beforeEach } from "vitest"

// Mock Clarity contract functions for testing
const mockClarityContract = {
  projects: new Map(),
  buildingComponents: new Map(),
  designChanges: new Map(),
  projectPermissions: new Map(),
  nextProjectId: 1,
  nextComponentId: 1,
  nextChangeId: 1,
}

// Mock transaction sender
let mockTxSender = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"

// Helper functions to simulate Clarity contract behavior
function createProject(name: string, location: string, projectType: string, totalBudget: number, description: string) {
  if (!name || !location || totalBudget <= 0) {
    return { error: "ERR-INVALID-INPUT" }
  }
  
  const projectId = mockClarityContract.nextProjectId++
  mockClarityContract.projects.set(projectId, {
    name,
    owner: mockTxSender,
    location,
    projectType,
    totalBudget,
    createdAt: Date.now(),
    status: "planning",
    description,
  })
  
  mockClarityContract.projectPermissions.set(`${projectId}-${mockTxSender}`, {
    role: "owner",
    permissions: ["read", "write", "approve", "manage-users", "manage-budget"],
    grantedBy: mockTxSender,
    grantedAt: Date.now(),
  })
  
  return { success: projectId }
}

function getProject(projectId: number) {
  return mockClarityContract.projects.get(projectId) || null
}

function addBuildingComponent(
    projectId: number,
    componentType: string,
    specifications: string,
    dimensions: string,
    materials: string,
    costEstimate: number,
) {
  if (!mockClarityContract.projects.has(projectId)) {
    return { error: "ERR-PROJECT-NOT-FOUND" }
  }
  
  if (!componentType || !specifications || costEstimate < 0) {
    return { error: "ERR-INVALID-INPUT" }
  }
  
  const componentId = mockClarityContract.nextComponentId++
  mockClarityContract.buildingComponents.set(`${projectId}-${componentId}`, {
    componentType,
    specifications,
    dimensions,
    materials,
    costEstimate,
    installationDate: null,
    status: "planned",
  })
  
  return { success: componentId }
}

function requestDesignChange(
    projectId: number,
    description: string,
    changeType: string,
    costImpact: number,
    timelineImpact: number,
    requiredApprovals: number,
) {
  if (!mockClarityContract.projects.has(projectId)) {
    return { error: "ERR-PROJECT-NOT-FOUND" }
  }
  
  if (!description || requiredApprovals <= 0 || requiredApprovals > 10) {
    return { error: "ERR-INVALID-INPUT" }
  }
  
  const changeId = mockClarityContract.nextChangeId++
  mockClarityContract.designChanges.set(`${projectId}-${changeId}`, {
    description,
    requestedBy: mockTxSender,
    changeType,
    costImpact,
    timelineImpact,
    status: "pending",
    createdAt: Date.now(),
    approvedBy: [],
    requiredApprovals,
  })
  
  return { success: changeId }
}

describe("BIM Core Contract", () => {
  beforeEach(() => {
    // Reset mock state before each test
    mockClarityContract.projects.clear()
    mockClarityContract.buildingComponents.clear()
    mockClarityContract.designChanges.clear()
    mockClarityContract.projectPermissions.clear()
    mockClarityContract.nextProjectId = 1
    mockClarityContract.nextComponentId = 1
    mockClarityContract.nextChangeId = 1
    mockTxSender = "ST1PQHQKV0RJXZFY1DGX8MNSNYVE3VGZJSRTPGZGM"
  })
  
  describe("Project Management", () => {
    it("should create a new project successfully", () => {
      const result = createProject(
          "Test Building",
          "123 Main St",
          "Commercial",
          1000000,
          "A test commercial building project",
      )
      
      expect(result.success).toBe(1)
      
      const project = getProject(1)
      expect(project).toBeTruthy()
      expect(project?.name).toBe("Test Building")
      expect(project?.owner).toBe(mockTxSender)
      expect(project?.status).toBe("planning")
    })
    
    it("should fail to create project with invalid input", () => {
      const result = createProject("", "Location", "Type", 0, "Description")
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
    
    it("should fail to create project with zero budget", () => {
      const result = createProject("Name", "Location", "Type", 0, "Description")
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Building Components", () => {
    beforeEach(() => {
      createProject("Test Project", "Location", "Type", 100000, "Description")
    })
    
    it("should add building component successfully", () => {
      const result = addBuildingComponent(
          1,
          "Foundation",
          "Concrete foundation with steel reinforcement",
          "50x30x3 meters",
          "Concrete, Steel rebar",
          50000,
      )
      
      expect(result.success).toBe(1)
      
      const component = mockClarityContract.buildingComponents.get("1-1")
      expect(component).toBeTruthy()
      expect(component?.componentType).toBe("Foundation")
      expect(component?.status).toBe("planned")
    })
    
    it("should fail to add component to non-existent project", () => {
      const result = addBuildingComponent(999, "Type", "Specs", "Dims", "Materials", 1000)
      expect(result.error).toBe("ERR-PROJECT-NOT-FOUND")
    })
    
    it("should fail to add component with empty specifications", () => {
      const result = addBuildingComponent(1, "Type", "", "Dims", "Materials", 1000)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Design Changes", () => {
    beforeEach(() => {
      createProject("Test Project", "Location", "Type", 100000, "Description")
    })
    
    it("should request design change successfully", () => {
      const result = requestDesignChange(1, "Change foundation depth from 3m to 4m", "structural", 15000, 7, 2)
      
      expect(result.success).toBe(1)
      
      const change = mockClarityContract.designChanges.get("1-1")
      expect(change).toBeTruthy()
      expect(change?.status).toBe("pending")
      expect(change?.requiredApprovals).toBe(2)
    })
    
    it("should fail to request change for non-existent project", () => {
      const result = requestDesignChange(999, "Description", "Type", 1000, 5, 1)
      expect(result.error).toBe("ERR-PROJECT-NOT-FOUND")
    })
    
    it("should fail with invalid required approvals", () => {
      const result = requestDesignChange(1, "Description", "Type", 1000, 5, 0)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
    
    it("should fail with too many required approvals", () => {
      const result = requestDesignChange(1, "Description", "Type", 1000, 5, 15)
      expect(result.error).toBe("ERR-INVALID-INPUT")
    })
  })
  
  describe("Authorization", () => {
    it("should grant owner permissions on project creation", () => {
      createProject("Test Project", "Location", "Type", 100000, "Description")
      
      const permissions = mockClarityContract.projectPermissions.get(`1-${mockTxSender}`)
      expect(permissions).toBeTruthy()
      expect(permissions?.role).toBe("owner")
      expect(permissions?.permissions).toContain("read")
      expect(permissions?.permissions).toContain("write")
      expect(permissions?.permissions).toContain("approve")
    })
  })
  
  describe("Edge Cases", () => {
    it("should handle maximum string lengths", () => {
      const longName = "A".repeat(100)
      const longLocation = "B".repeat(200)
      const longDescription = "C".repeat(500)
      
      const result = createProject(longName, longLocation, "Type", 100000, longDescription)
      expect(result.success).toBe(1)
    })
    
    it("should handle large budget values", () => {
      const result = createProject("Project", "Location", "Type", 999999999, "Description")
      expect(result.success).toBe(1)
    })
  })
})
