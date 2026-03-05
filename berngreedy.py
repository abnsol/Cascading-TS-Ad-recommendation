import numpy as np

TRUE_PROBABILITY = [0.10,0.18,0.55,0.08,0.25]

class BernGreedy:
    def __init__(self,k):
        self.k = k
        self.alphas = np.ones(k)
        self.betas = np.ones(k)
    
    def run_greedy(self,time_stamp):
        
        for i in range(time_stamp):
            max_idx, max_val = (-1, float("-inf"))
            
            # sample  & select action
            for arm in range(self.k):
                prob_arm = self.alphas[arm]/(self.alphas[arm] + self.betas[arm])

                if max_val < prob_arm:
                    max_idx, max_val = arm, prob_arm
                
                print(f"prob for arm {arm}:{prob_arm}")

            
            # take action & update distribution
            true_arm_prob = TRUE_PROBABILITY[max_idx]
            cur_arm_prob = np.random.rand()
            if true_arm_prob <= cur_arm_prob:
                self.alphas[max_idx] += 1
            else:
                self.betas[max_idx] += 1
            
            print(f"Selected arm: {max_idx}, RandomProbability: {cur_arm_prob} True Probability: {true_arm_prob}")
        
        print("Alphas:",self.alphas.tolist())
        print("Betas:", self.betas.tolist())

new_inst = BernGreedy(5)
new_inst.run_greedy(20)


                



